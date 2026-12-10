#include "MomoVoice.hpp"
#include "LayeredAirflowView.hpp"
#include <QGuiApplication>
#include <QQmlEngine>
#include <QQmlContext>
#include <QQmlComponent>
#include <QQmlListReference>
#include <QQuickWindow>
#include <QQuickGraphicsConfiguration>
#include <QDir>
#include <QImage>
#include <QTimer>
#include <QFile>
#include <QMutex>
#include <QMutexLocker>
#include <cstdio>
#include <QDebug>
#include <memory>

namespace {
QString verifyLog;
QMutex logLock;
void captureLog(QtMsgType, const QMessageLogContext &, const QString &msg) {
    QMutexLocker lock(&logLock);
    if(!verifyLog.isEmpty()) {
        QFile f(verifyLog);
        if(f.open(QIODevice::WriteOnly | QIODevice::Append)) {
            f.write(msg.toUtf8()); f.write("\n");
        }
    }
    std::fprintf(stderr,"%s\n",msg.toUtf8().constData());
}
}
int main(int argc,char **argv){
    QGuiApplication app(argc,argv);
    qSetMessagePattern("%{message}");
    const auto args=app.arguments();
    if(args.size()<3){qCritical()<<"Usage: SakuraFluidStage2 <Sakura GT directory> <lab directory> [--verify]";return 2;}
    const QDir base(args.at(1)), lab(args.at(2));
    if(args.contains("--verify")) {
        verifyLog=lab.filePath("qt-events.txt");
        QFile f(verifyLog);
        if(f.open(QIODevice::WriteOnly | QIODevice::Truncate))f.close();
        qInstallMessageHandler(captureLog);
    }
    qmlRegisterType<MistReviewView>("SakuraLab",1,0,"FluidView");
    QQmlEngine engine;
    engine.rootContext()->setContextProperty("previewAudioAvailable",QFile::exists(base.filePath("assets/demo.wav")));
    const auto mainPath=base.filePath("Main.qml");
    QFile qmlSource(mainPath);
    if(!qmlSource.open(QIODevice::ReadOnly)){qCritical()<<"Cannot open cockpit"<<mainPath;return 3;}
    auto qml=qmlSource.readAll();
    const auto edit=[&](const QByteArray &before,const QByteArray &after){
        if(qml.count(before)!=1)return false;
        qml.replace(before,after);return true;
    };
    if(!edit("property bool cinematicGrade: false","property bool cinematicGrade: true")
        || !edit("Qt.vector4d(app.gradeStrength,.38,.175,1)","Qt.vector4d(app.gradeStrength,.51,.125,1)")
        || !edit("    readonly property real cabinLightMix:", "    property bool liveFluidNight: false\n    readonly property real liveFluidDim: liveFluidNight ? cabinLightMix : 0\n    readonly property real cabinLightMix:")
        || !edit("probeExposure: app.airMix(1.68,.78,app.cabinLightMix)", "probeExposure: app.airMix(1.68,.78,app.cabinLightMix) * app.airMix(1,.48,app.liveFluidDim)")
        || !edit("brightness: .66; color:", "brightness: app.airMix(.66,.27,app.liveFluidDim); color:")
        || !edit("brightness: app.airMix(.33,.08,app.cabinLightMix)", "brightness: app.airMix(.33,.08,app.cabinLightMix) * app.airMix(1,.42,app.liveFluidDim)")
        || !edit("brightness: 1.20 * app.cabinLightMix", "brightness: app.airMix(1.20,.49,app.liveFluidDim) * app.cabinLightMix")){
        qCritical()<<"Cockpit lighting hooks changed; original files left untouched";return 3;
    }
    if(!edit("    property bool cinematicGrade: true",
        "    property bool cinematicGrade: true\n"
        "    property int sanctuaryKeyMode: 2\n"
        "    readonly property int sanctuaryKeyActive: parked && !inspectCabin && !airflowCameraUsing && cameraMode !== \"Top\" ? sanctuaryKeyMode : 0")
        || !edit("app.airMix(.66,.27,app.liveFluidDim)", "app.airMix(app.sanctuaryKeyActive === 2 ? .33 : .66,.27,app.liveFluidDim)")
        || !edit("app.airMix(.33,.08,app.cabinLightMix)", "app.airMix(app.sanctuaryKeyActive === 2 ? .22 : .33,.08,app.cabinLightMix)")
        || !edit("        JunctionCity {", "        DirectionalLight {\n"
            "            objectName: \"sanctuaryCarKey\"\n"
            "            scope: car\n"
            "            visible: app.sanctuaryKeyActive !== 0\n"
            "            eulerRotation: Qt.vector3d(-52,-28,0)\n"
            "            color: \"#fff2e4\"; brightness: app.sanctuaryKeyActive === 2 ? 1.55 : .86\n"
            "            castsShadow: false\n"
            "        }\n"
            "        JunctionCity {")
        || !edit("    Shortcut { sequence: \"F8\";", "    Shortcut { sequence: \"F9\"; onActivated: app.sanctuaryKeyMode = app.sanctuaryKeyMode === 0 ? 2 : 0 }\n"
             "    Shortcut { sequence: \"F8\";")) {
        qCritical()<<"Sanctuary lighting hooks changed";return 3;
    }

    if(!edit("    function airflowEye(t: real): vector3d {",
             "    readonly property real airflowHomeBlend: !airflowCabinView ? 1-easeAir(0,.34,airflowCameraTravel) : 0\n"
             "    function airflowHomeEye(t: real): vector3d {\n"
             "        const from=airflowEye(t), to=lens.scenePosition, b=airflowHomeBlend\n"
             "        return Qt.vector3d(airMix(from.x,to.x,b),airMix(from.y,to.y,b),airMix(from.z,to.z,b))\n"
             "    }\n"
             "    function airflowEye(t: real): vector3d {")
       || !edit("position: app.airflowEye(app.airflowCameraTravel)","position: app.airflowHomeEye(app.airflowCameraTravel)")
       || !edit("app.airMix(app.airMix(app.airflowStartPitch,-25,app.easeAir(0,.56,app.airflowCameraTravel)),-14,app.easeAir(.63,1,app.airflowCameraTravel)),",
                "app.airMix(app.airMix(app.airMix(app.airflowStartPitch,-25,app.easeAir(0,.56,app.airflowCameraTravel)),-14,app.easeAir(.63,1,app.airflowCameraTravel)),rig.eulerRotation.x,app.airflowHomeBlend),")
       || !edit("app.airMix(app.airflowStartYaw,180,app.easeAir(0,.56,app.airflowCameraTravel)),0)",
                "app.airMix(app.airMix(app.airflowStartYaw,180,app.easeAir(0,.56,app.airflowCameraTravel)),rig.eulerRotation.y,app.airflowHomeBlend),0)")
       || !edit("fieldOfView: app.airMix(app.airflowStartFov,62,app.easeAir(.18,.95,app.airflowCameraTravel))",
                "fieldOfView: app.airMix(app.airMix(app.airflowStartFov,62,app.easeAir(.18,.95,app.airflowCameraTravel)),lens.fieldOfView,app.airflowHomeBlend)")
       || !edit("(next>0 ? 1080 : 810)*distance", "(next>0 ? 1080 : 1440)*distance")
       || !edit("easeAir(.36,.66,airflowCameraTravel)*(1-easeAir(.91,1,airflowCameraTravel))",
                "easeAir(airflowCabinView ? .36 : .32,airflowCabinView ? .66 : .62,airflowCameraTravel)*(1-easeAir(airflowCabinView ? .91 : .94,1,airflowCameraTravel))")){
        qCritical()<<"Missing Airflow return camera hook"; return 3;
    }

    // Keep scene/navigation shortcuts; remove only old effect-comparison shortcuts.
    qml.replace("Shortcut { sequence: \"F7\";","Shortcut { enabled: false; sequence: \"F7\";");
    qml.replace("Shortcut { sequence: \"F8\";","Shortcut { enabled: false; sequence: \"F8\";");
    qml.replace("Shortcut { sequence: \"F9\";","Shortcut { enabled: false; sequence: \"F9\";");
    MomoVoice momoVoice(lab.absolutePath());
    engine.rootContext()->setContextProperty("momoVoice",&momoVoice);
    qml.replace("\r\n","\n");
    qml.replace("import QtQuick\n", QByteArray("import QtQuick\nimport \"") + QUrl::fromLocalFile(lab.absolutePath()).toEncoded() + "\" as MomoLab\n");
    qml.replace("    SakuraGTCockpit {","    MomoLab.VoiceCockpit {");
    qml.replace("        SakuraPark {","        MomoLab.RainPark {");
    QQmlComponent appQml(&engine);
    appQml.setData(qml,QUrl::fromLocalFile(mainPath));
    std::unique_ptr<QObject> hold(appQml.beginCreate(engine.rootContext()));
    auto *host=qobject_cast<QQuickWindow*>(hold.get());
    if(!host){qCritical()<<appQml.errors();return 3;}
    auto cfg=host->graphicsConfiguration();
    if(args.contains("--verify"))cfg.setTimestamps(true);
    host->setGraphicsConfiguration(cfg);
    appQml.completeCreate();
    if(appQml.isError()){qCritical()<<appQml.errors();return 4;}
    host->setTitle("Sakura GT | Mist studies");
    QQmlContext labContext(engine.rootContext());
    labContext.setContextProperty("host",host);
    labContext.setContextProperty("baselineFlow",host->findChild<QObject*>("sanctuaryShaderAirflow"));
    labContext.setContextProperty("sceneView",host->findChild<QObject*>("nativeVoxelScene"));
    auto *groveMesh=host->findChild<QObject*>("windshieldBlossomGrove");
    const QQmlListReference materials(groveMesh,"materials");
    if(!materials.isValid() || materials.count()<1){qCritical()<<"Cannot find the shared Sakura grove material";return 5;}
    labContext.setContextProperty("sanctuaryBackdropMaterial",materials.at(0));
    labContext.setContextProperty("autoVerify",args.contains("--verify"));
    labContext.setContextProperty("sceneCheck",args.contains("--scene-check"));
    QVariantList lanternGlowMaterials, headlampGlowMaterials;
    for(auto *o:host->findChildren<QObject*>()){
        const auto frag=o->property("fragmentShader").toUrl().fileName();
        const auto vert=o->property("vertexShader").toUrl().fileName();
        if(frag=="LocalLampGlow.frag" && vert=="LanternBillboard.vert")
            lanternGlowMaterials.push_back(QVariant::fromValue(o));
        if(frag=="FrontLampGlow.frag" && vert=="HeadlampBillboard.vert")
            headlampGlowMaterials.push_back(QVariant::fromValue(o));
    }
    qInfo()<<"GLOW_MATERIALS"<<lanternGlowMaterials.size()<<headlampGlowMaterials.size();
    labContext.setContextProperty("lanternGlowMaterials",lanternGlowMaterials);
    labContext.setContextProperty("headlampGlowMaterials",headlampGlowMaterials);
    labContext.setContextProperty("labUrl",QUrl::fromLocalFile(lab.absolutePath()+"/"));
    QQmlComponent overlayQml(&engine,QUrl::fromLocalFile(lab.filePath("LayeredAirflow.qml")));
    std::unique_ptr<QObject> overlay(overlayQml.create(&labContext));
    auto *surface=qobject_cast<QQuickItem*>(overlay.get());
    if(!surface){qCritical()<<overlayQml.errors();return 5;}
    surface->setParentItem(host->contentItem());
    host->setTitle("Sakura GT");
    if(args.contains("--reach-qa")){
        auto *flow=surface->findChild<QObject*>("stage2LiveFluid");
        if(!flow)return 13;
        const QString label="Layered";
        QTimer::singleShot(12500,host,[&,flow,label]{
            const bool pass=flow->property("running").toBool() && flow->property("outletCount").toInt()==4 &&
                flow->property("stylePreset").toInt()==3 && flow->property("steps").toInt()>30;
            const bool saved=host->grabWindow().save(lab.filePath("Sakura GT - Clean Airflow.png"));
            qInfo()<<"LAYERED_REACH"<<label<<pass<<saved;
            host->setProperty("fan",0);
            QTimer::singleShot(450,host,[&,flow,label,pass,saved]{
                const bool off=!flow->property("running").toBool();
                bool offSaved=host->grabWindow().save(lab.filePath("Sakura GT - Clean Airflow Off.png"));
                qInfo()<<"LAYERED_FAN_OFF"<<off<<offSaved;
                app.exit(pass&&saved&&off&&offSaved?0:14);
            });
        });
    }
    if(args.contains("--verify")){
        QObject::connect(&engine,&QQmlEngine::quit,&app,&QCoreApplication::quit);
        QTimer capture;
        QObject::connect(&capture,&QTimer::timeout,&app,[&]{
            const auto filename=surface->property("requestedCapture").toString();
            if(filename.isEmpty())return;
            surface->setProperty("requestedCapture",QString());
            const bool saved=host->grabWindow().save(lab.filePath(filename));
            qInfo()<<"CAPTURE"<<filename<<saved;
            surface->setProperty("captureOK",saved);
        });
        capture.start(50);
        QTimer::singleShot(135000,&app,[&app]{qCritical()<<"Airflow verify timed out";app.exit(6);});
        const auto result=app.exec();
        return result?result:surface->property("verificationPassed").toBool()?0:7;
    }
    if(args.contains("--rain-qa") || args.contains("--rain-preview")){
        auto *park=host->findChild<QObject*>("sakuraParkScene");
        auto *cockpit=host->findChild<QObject*>("horizonCockpit");
        auto *streak=host->findChild<QObject*>("rainStreakBatch");
        auto *splash=host->findChild<QObject*>("rainSplashBatch");
        if(!(park&&cockpit&&streak&&splash))return 9;
        QTimer::singleShot(1100,host,[cockpit]{cockpit->setProperty("cabinWeather",QString("Rain"));});
        if(args.contains("--rain-qa")){
            QTimer::singleShot(2700,host,[=]{host->setProperty("freezeScene",true);park->setProperty("rainPhase",.48);park->setProperty("rainEnhancement",false);});
            QTimer::singleShot(3900,host,[&,park]{qInfo()<<"RAIN_BASE_CAPTURE"<<host->grabWindow().save(lab.filePath("Sakura Rain - Original.png"));park->setProperty("rainEnhancement",true);});
            QTimer::singleShot(5000,host,[&,park,streak,splash,cockpit]{
                bool ok=park->property("raining").toBool()&&streak->property("visible").toBool()&&splash->property("visible").toBool();
                bool saved=host->grabWindow().save(lab.filePath("Sakura Rain - Wet Pavers.png"));
                qInfo()<<"RAIN_NEW_CAPTURE"<<ok<<saved;
                cockpit->setProperty("cabinWeather",QString("Blossom"));
            });
            QTimer::singleShot(6200,host,[&,park,streak,splash]{
                bool ok=!park->property("raining").toBool()&&!streak->property("visible").toBool()&&!splash->property("visible").toBool();
                qInfo()<<"RAIN_BLOSSOM_RESTORE"<<ok;app.exit(ok?0:8);
            });
        }
    }
    if(args.contains("--momo-qa")){
        QTimer::singleShot(1100,host,[host]{
            if(auto *cockpit=host->findChild<QObject*>("horizonCockpit")) cockpit->setProperty("page","Momo");
        });
        QTimer::singleShot(2500,host,[&]{momoVoice.testFixture(lab.filePath("voice-test.wav"));});
        QTimer::singleShot(11000,host,[&]{
            bool ok=QFileInfo(lab.filePath("momo-qa-reply.wav")).size()>1024 && host->property("leftTemp").toInt()==23 && momoVoice.state()=="idle" && bool(host->findChild<QObject*>("momoTalk"));
            auto *cockpit=host->findChild<QObject*>("horizonCockpit");
            if(cockpit) cockpit->setProperty("page",QString("Vehicle"));
            ok=ok && momoVoice.state()=="idle";
            bool saved=host->grabWindow().save(lab.filePath("Sakura GT - Momo verified.png"));
            qInfo()<<"MOMO_VOICE_QA"<<ok<<saved<<host->property("leftTemp").toInt()<<momoVoice.state();
            app.exit(ok?0:8);
        });
    }
    if(args.contains("--momo-preview")){
        QTimer::singleShot(1100,host,[host]{
            if(auto *cockpit=host->findChild<QObject*>("horizonCockpit")) cockpit->setProperty("page","Momo");
        });
        if(args.contains("--momo-capture")) QTimer::singleShot(4200,host,[host,&lab]{
            qInfo()<<"MOMO_CAPTURE"<<host->grabWindow().save(lab.filePath("Sakura GT - Momo.png"))
                   <<bool(host->findChild<QObject*>("momoTalk"));
        });
    }
    return app.exec();
}




