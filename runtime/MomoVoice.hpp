#pragma once
#include <QObject>
#include <QProcess>
#include <QTimer>
#include <QDir>
#include <QFileInfo>
#include <QByteArray>

class MomoVoice : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString state READ state NOTIFY stateChanged)
    Q_PROPERTY(QString status READ status NOTIFY stateChanged)
public:
    explicit MomoVoice(QString dir) : program(QDir(dir).filePath("MomoSpeech.exe")) {
        process.setCreateProcessArgumentsModifier([](QProcess::CreateProcessArguments *a){a->flags |= 0x08000000;});
        watchdog.setSingleShot(true);
        connect(&watchdog,&QTimer::timeout,this,[this]{auto active=phase;cancel();if(active=="listen") change("error","Voice timed out. Tap to try again.");});
        connect(&process,&QProcess::readyReadStandardOutput,this,[this]{
            output+=process.readAllStandardOutput();
            if(phase=="listen" && output.contains("READY") && mode=="starting") change("listening","Listening…");
        });
        connect(&process,qOverload<int,QProcess::ExitStatus>(&QProcess::finished),this,[this](int code,QProcess::ExitStatus){
            watchdog.stop();
            output+=process.readAllStandardOutput();
            const auto op=phase;phase.clear();
            if(op=="listen") {
                if(code!=0){change("error","Microphone or speech recognition unavailable.");return;}
                for(auto line:output.split('\n')) if(line.trimmed().startsWith("HEARD:")){
                    change("idle","Tap to talk");
                    emit heard(QString::fromUtf8(line.trimmed().mid(6)));
                    return;
                }
                change("idle","Try saying “make it warmer.”");
            } else if(op=="say") change(code==0?"idle":"error",code==0?"Tap to talk":"Voice playback unavailable.");
        });
        connect(&process,&QProcess::errorOccurred,this,[this](QProcess::ProcessError e){
            if(e!=QProcess::FailedToStart||phase.isEmpty())return;
            phase.clear();watchdog.stop();change("error","Windows speech is unavailable.");
        });
    }
    ~MomoVoice() override { if(process.state()!=QProcess::NotRunning){process.kill();process.waitForFinished(1500);} }
    QString state() const { return mode; }
    QString status() const { return label; }
    void testFixture(const QString &wav) { testReply=QDir(QFileInfo(wav).absolutePath()).filePath("momo-qa-reply.wav"); change("starting","Opening speech test…"); start("fixture",wav); }
    Q_INVOKABLE void listen() { if(process.state()==QProcess::NotRunning){change("starting","Opening microphone…");start("listen",{});} }
    Q_INVOKABLE void say(const QString &reply) { if(process.state()==QProcess::NotRunning){change("speaking","Speaking…");start("say",reply); } }
    Q_INVOKABLE void cancel() {
        phase.clear();watchdog.stop();
        if(process.state()!=QProcess::NotRunning)process.kill();
        change("idle","Tap to talk");
    }
signals:
    void stateChanged();
    void heard(QString phrase);
private:
    void change(QString s,QString l){mode=s;label=l;emit stateChanged();}
    void start(QString operation,QString value){
        phase=operation=="fixture"?"listen":operation; output.clear();
        QStringList args{operation};
        if(!value.isEmpty())args<<value;
        if(operation=="say" && !testReply.isEmpty()) { args[0]="sayfile"; args<<testReply; }
        process.start(program,args);
        watchdog.start(14000);
    }
    QProcess process;
    QTimer watchdog;
    QByteArray output;
    QString testReply,program,phase,mode="idle",label="Tap to talk";
};