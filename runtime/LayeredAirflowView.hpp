#pragma once
#include "FourFluid.hpp"
#include <QVariantList>
#include <QVector2D>
#include <QQuickItem>
#include <QSGGeometryNode>
#include <QSGVertexColorMaterial>
#include <QTimer>
#include <QCoreApplication>
#include <QElapsedTimer>
#include <array>
#include <cmath>

class MistReviewView : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(bool running READ running WRITE setRunning NOTIFY runningChanged)
    Q_PROPERTY(float fan MEMBER fan_ NOTIFY tuningChanged)
    Q_PROPERTY(float aim MEMBER aim_ NOTIFY tuningChanged)
    Q_PROPERTY(float temperature MEMBER temp_ NOTIFY tuningChanged)
    Q_PROPERTY(bool seat READ seat WRITE setSeat NOTIFY seatChanged)
    Q_PROPERTY(double lastTickMs READ lastTickMs NOTIFY tickChanged)
    Q_PROPERTY(int steps READ steps NOTIFY tickChanged)
    Q_PROPERTY(QVariantList outlets READ outlets WRITE setOutlets NOTIFY outletsChanged)
    Q_PROPERTY(int outletCount READ outletCount NOTIFY outletsChanged)
    Q_PROPERTY(int stylePreset READ stylePreset CONSTANT)
public:
    MistReviewView(QQuickItem *parent=nullptr):QQuickItem(parent){
        setFlag(ItemHasContents,true);
        timer_.setTimerType(Qt::PreciseTimer);timer_.setInterval(33);
        connect(&timer_,&QTimer::timeout,this,[this]{tick();});
    }
    int stylePreset()const {return preset_;}
    Q_INVOKABLE void presentFrame(){if(running())update();}
    bool running() const{return timer_.isActive();}
    void setRunning(bool on){
        if(on==running())return;
        if(on){reset();timer_.start();}
        else{timer_.stop();update();}
        emit runningChanged();
    }
    bool seat() const{return f_.seat();}
    void setSeat(bool on){
        if(on==seat())return;
        f_.setSeat(on);reset();emit seatChanged();
    }
    double lastTickMs() const{return lastMs_;}
    int steps() const{return steps_;}
    QVariantList outlets()const{return outlets_;}
    int outletCount()const{return f_.emitterCount();}
    void setOutlets(const QVariantList& list){
        if(list==outlets_)return;
        if(list.size()!=1&&list.size()!=4)return;
        std::array<sakura::Vec,4> positions{};
        for(int i=0;i<list.size();i++){
            const auto p=list[i].value<QVector2D>();
            if(!std::isfinite(p.x())||!std::isfinite(p.y()))return;
            positions[i]={std::clamp(p.x(),.04f,.96f),std::clamp(p.y(),.06f,.24f)};
        }
        outlets_=list;f_.setEmitters(positions,int(list.size()));reset();emit outletsChanged();
    }
signals:
    void runningChanged();
    void tuningChanged();
    void seatChanged();
    void tickChanged();
    void outletsChanged();
    void styleChanged();
protected:
    QSGNode *updatePaintNode(QSGNode *old,UpdatePaintNodeData*) override {
        if(!running()){delete old;return nullptr;}
        auto *node=static_cast<QSGGeometryNode*>(old);
        const bool haze=preset_==1 || preset_==3, strands=preset_!=1;
        const bool fanAroundSeats=preset_==3 && longLayered_ && f_.emitterCount()==4;
        constexpr int Branches=6, Cross=11, Knots=25;
        const int branchVertices=fanAroundSeats?Branches*(Cross-1)*(Knots-1)*6:0;
        const int count=branchVertices+(haze?(sakura::Fluid::W-1)*(sakura::Fluid::H-1)*6:0)+(strands?ParticleCount*(Tail-1)*12:0);
        if(!node){
            node=new QSGGeometryNode;
            auto *g=new QSGGeometry(QSGGeometry::defaultAttributes_ColoredPoint2D(),count);
            g->setDrawingMode(QSGGeometry::DrawTriangles);
            g->setVertexDataPattern(QSGGeometry::StreamPattern);
            node->setGeometry(g);node->setFlag(QSGNode::OwnsGeometry);
            auto *material=new QSGVertexColorMaterial;
            material->setFlag(QSGMaterial::Blending);
            node->setMaterial(material);node->setFlag(QSGNode::OwnsMaterial);
        }
        if(node->geometry()->vertexCount()!=count)node->geometry()->allocate(count);
        auto *v=node->geometry()->vertexDataAsColoredPoint2D();
        const float w=width(),h=height(), warm=std::clamp((temp_-21.f)/8,0.f,1.f);
        auto ease=[](float lo,float hi,float x){
            float a=std::clamp((x-lo)/(hi-lo),0.f,1.f);return a*a*(3.f-2.f*a);
        };
        const bool extended = preset_==3 && longLayered_;
        // Extend just the downstream view projection; keep the vent positions fixed.
        auto reach=[&](float y){
            const float downstream=std::max(0.f,y-.28f);
            return y+(extended?.17f:0.f)*ease(0.f,.67f,downstream);
        };
        auto project=[&](sakura::Vec q){
            const float beyond=std::max(0.f,q.y-.70f);
            return sakura::Vec{q.x*w,(reach(q.y)+(extended?.60f:1.6f)*beyond*beyond)*h};
        };
        auto dockFade=[&](float py){return extended && parentItem()?1.f-.94f*ease(.83f,.967f,(float(y())+py)/float(std::max(1.0,parentItem()->height()))):1.f;};
        const float blend=stepAge_.isValid()?std::clamp(float(stepAge_.nsecsElapsed()/33000000.0),0.f,1.f):1.f;

        if(haze){
            constexpr int W=sakura::Fluid::W,H=sakura::Fluid::H;
            std::array<QSGGeometry::ColoredPoint2D,sakura::Fluid::N> points;
            for(int yy=0;yy<H;yy++)for(int xx=0;xx<W;xx++){
                const auto idx=gridIndex(xx,yy);
                const float x=float(xx)/(W-1),y=float(yy)/(H-1);
                const auto p=project({x,y});
                const float d=priorDensity_[idx]+(density_[idx]-priorDensity_[idx])*blend;
                const float trim=ease(.035f,.09f,std::min(x,1.f-x))*(1.f-ease(extended?.87f:.75f,.99f,y));
                float originY=.12f, nearest=2.f;
                for(int o=0;o<f_.emitterCount();o++){
                    const auto e=f_.emitter(o);
                    if(std::abs(e.x-x)<nearest){nearest=std::abs(e.x-x);originY=e.y;}
                }
                const float inner=.058f+.262f*ease(.16f,.56f,y);
                const float seats=f_.emitterCount()==4?ease(inner-.024f,inner+.036f,std::min(x,1.f-x)):1.f;
                const float console=ease(.46f,.49f,x)*(1.f-ease(.53f,.57f,x))*ease(.38f,.51f,y);
                const bool layered=preset_==3;
                const float sourceGate=ease(.018f,.124f,y-originY);
                const float drift=layered?.86f+.14f*std::sin(xx*.55f+yy*.31f-steps_*.075f):1.f;
                const float a=(layered?(extended?.32f:.35f):.55f)*ease(extended?.0035f:.010f,layered?(extended?.32f:.37f):.43f,d)*sourceGate*trim*(extended?1.f+.12f*ease(.41f,.68f,y):1.f)*seats*(1.f-.90f*console)*drift*dockFade(p.y);
                const float bright=ease(.23f,.78f,d);
                points[idx].set(p.x,p.y,uchar((165.f+65.f*warm+21.f*bright)*a),
                    uchar((232.f-65.f*warm+21.f*bright)*a),uchar((226.f+24.f*bright)*a),uchar(255.f*a));
            }
            for(int yy=0;yy<H-1;yy++) for(int xx=0;xx<W-1;xx++){
                const auto i=gridIndex(xx,yy);
                for(int j : {i,i+1,i+W,i+1,i+W+1,i+W})*v++=points[j];
            }
            if(!strands){node->geometry()->markVertexDataDirty();node->markDirty(QSGNode::DirtyGeometry);return node;}
        }

        const bool curl=preset_==2, layered=preset_==3, tunnel=preset_==4;
        for(const auto &p:trails_){
            const auto outlet=f_.emitter(p.outlet);
            const float age=std::max(0.f,float(p.age)-1.f+blend);
            const float life=ease(0,4,age)*ease(0,std::min(24.f,p.life*.40f),float(p.life)-age);
            sakura::Vec curve[Tail];
            for(int j=0;j<Tail;j++){
                const auto a=p.p[j],b=p.p[j+1];
                curve[j]={b.x+(a.x-b.x)*blend,b.y+(a.y-b.y)*blend};
                const float adv=ease(.04f,.28f,curve[j].y-outlet.y);
                if(curl)curve[j].x+=.015f*adv*std::sin(curve[j].y*23.f+p.grain*7.f+age*.058f);
                if(layered)curve[j].x+=.009f*adv*std::sin(curve[j].y*27.f+p.grain*6.f);
            }
            if(Tail>2){
                auto prev=curve[0];
                for(int j=1;j<Tail-1;j++){
                    const auto cur=curve[j],next=curve[j+1];
                    curve[j]={(prev.x+2.f*cur.x+next.x)*.25f,(prev.y+2.f*cur.y+next.y)*.25f};
                    prev=cur;
                }
            }
            QSGGeometry::ColoredPoint2D strip[Tail*3]; auto *out=strip;
            for(int j=0;j<Tail;j++){
                const auto q=curve[j];
                const auto a=project(curve[std::max(0,j-1)]), b=project(curve[std::min(Tail-1,j+1)]);
                const auto c=project(q);
                const float dx=b.x-a.x,dy=b.y-a.y,len=std::hypot(dx,dy);
                const float u=float(j)/(Tail-1);
                const float taper=(1.f-ease(tunnel?.60f:layered?.29f:.42f,1.f,u))*(.76f+.24f*ease(0,.14f,u));
                const float console=ease(.43f,.48f,q.x)*(1.f-ease(.53f,.59f,q.x))
                                    *ease(.39f,.48f,q.y)*(1.f-ease(.79f,.91f,q.y));
                const float seatFade=f_.seat()?ease(.94f,1.26f,f_.seatDistance(q.x,q.y)):1.f;
                const float sourceY=f_.emitter(p.outlet).y;
                const float air=ease(sourceY+.015f,sourceY+.118f,q.y)*(1.f-(extended?.58f:.85f)*ease(extended?.62f:.56f,.92f,q.y));
                const float edge=(1.f-ease(extended?.91f:.87f,.98f,q.y))*ease(.015f,.075f,q.x)*(1.f-ease(.925f,.99f,q.x));
                float cabinMask=1.f;
                if(f_.emitterCount()==4){
                    const float inner=.058f+.262f*ease(.16f,.56f,q.y);
                    cabinMask=ease(inner-.032f,inner+.032f,std::min(q.x,1.f-q.x));
                }
                                const float pulse=curl ? (.53f+.47f*ease(.05f,.85f,.5f+.5f*std::sin(age*.18f-u*7.f+p.grain*9.f))) : 1.f;
                const float opacity=layered?(extended?.048f:.12f):curl?.34f:tunnel?.43f:.32f;
                const float sparse=tunnel && p.grain>.70f ? 0.f:1.f;
                const float alpha=(len>.08f) ?
                    opacity*sparse*(1.f+.53f*p.grain)*life*taper*air*edge*(1.f-.94f*console)*seatFade*cabinMask*pulse*dockFade(c.y)*ease(float(j),float(j)+1.4f,age) : 0.f;
                const float spread=layered?2.45f:curl?1.86f:tunnel?.77f:1.45f;
                const float radius=(.40f+5.25f*ease(sourceY,sourceY+.38f,q.y))*(h/300.f)*spread*(.66f+.48f*p.grain)*(.60f+.40f*taper);
                const float inv=radius/std::max(.08f,len);
                const auto ink=[alpha](float x){return uchar(std::clamp(x*alpha,0.f,255.f));};
                out++->set(c.x,c.y,ink((tunnel?180.f:165.f)+warm*67.f+p.grain*16.f),ink(246.f-warm*88.f+p.grain*6.f),
                         ink(218.f+warm*1.f+p.grain*22.f),uchar(255.f*alpha));
                out++->set(c.x-dy*inv,c.y+dx*inv,0,0,0,0);
                out++->set(c.x+dy*inv,c.y-dx*inv,0,0,0,0);
            }
            for(int j=0;j<Tail-1;j++){
                const int a=j*3,b=a+3;
                for(int k: {a,a+1,b,a+1,b+1,b,a+2,a,b+2,a,b,b+2}) *v++=strip[k];
            }
        }
        if(fanAroundSeats && parentItem()){
            // One feathered density field per route. Vent direction steers the field;
            // dilution and increasing cross-section turn the core into diffuse haze.
            constexpr int outlets[Branches]={0,0,1,1,2,3};
            constexpr float exitX[Branches]={.18f,.22f,.39f,.46f,.68f,.82f};
            constexpr float exitY[Branches]={.83f,.94f,1.015f,.89f,1.015f,.83f};
            constexpr float weights[Branches]={.64f,.52f,.83f,.34f,.91f,1.0f};
            const float viewportW=parentItem()->width(),viewportH=parentItem()->height();
            const float scale=viewportH/975.f;
            const float t=(float(steps_)+blend)/30.f;
            const float fan=std::clamp(fan_,0.f,1.f);
            for(int branch=0;branch<Branches;++branch){
                const auto o=f_.emitter(outlets[branch]);
                const auto p0=project(o);
                const auto jet=f_.velocity(o.x*(sakura::Fluid::W-1),(o.y+.07f)*(sakura::Fluid::H-1));
                const float endX=(exitX[branch]+.095f*aim_)*viewportW-float(x());
                const float endY=exitY[branch]*viewportH-float(y());
                const float shift=endX-p0.x, depth=std::max(40.f,endY-p0.y);
                auto center=[&](float u){
                    const float b=1.f-u, side=branch<4?-1.f:1.f;
                    const float c1=p0.x+jet.x*.64f+side*(branch==1?134.f:9.f)*viewportW/1800.f;
                    const float c2=p0.x+shift*.50f;
                    const float wobble=scale*ease(.08f,.75f,u)*(8.f*std::sin(u*9.f-t*2.f+branch)+
                        5.f*std::sin(u*19.f-t*3.1f+branch*1.7f));
                    return sakura::Vec{b*b*b*p0.x+3*b*b*u*c1+3*b*u*u*c2+u*u*u*endX+wobble,p0.y+u*depth};
                };
                QSGGeometry::ColoredPoint2D plume[Knots*Cross];
                for(int j=0;j<Knots;++j){
                    const float u=float(j)/(Knots-1),spread=.23f*u+.77f*ease(.08f,1.f,u);
                    const auto p=center(u),a=center(std::max(0.f,u-.018f)),b=center(std::min(1.f,u+.018f));
                    const float dx=b.x-a.x,dy=b.y-a.y,inv=1.f/std::max(.08f,std::hypot(dx,dy));
                    // Keep the vent fit; widen gradually through the full downstream path.
                    const float width=scale*(13.f+151.f*spread)*(1.f+.08f*std::sin(u*13.f-t*1.5f+branch));
                    const float falloff=(1.f-.75f*ease(.18f,.90f,u))*(1.f-ease(.84f,1.f,u));
                    const float core=.31f*weights[branch]*std::sqrt(fan)*ease(.025f,.14f,u)*falloff;
                    for(int i=0;i<Cross;++i){
                        const float side=2.f*i/(Cross-1)-1.f;
                        const float px=p.x+dy*inv*width*side,py=p.y-dx*inv*width*side;
                        const float feather=std::exp(-(4.9f-2.f*spread)*side*side)*(1.f-ease(.64f,1.f,std::abs(side)));
                        const float texture=.68f+.20f*std::sin(u*20.f-t*(2.5f+fan*3.f)+side*3.f+branch)+
                            .12f*std::sin(u*42.f-t*(3.3f+fan*4.f)-side*6.f+branch*1.9f);
                                                // Triple the visual density through transmittance, not three render layers.
                        const float thin=std::clamp(core*feather*texture,0.f,.85f);
                        const float tr=1.f-thin;
                        const float alpha=(1.f-tr*tr*tr)*dockFade(py);
                        plume[j*Cross+i].set(px,py,uchar((174.f+58.f*warm)*alpha),
                            uchar((235.f-59.f*warm)*alpha),uchar(226.f*alpha),uchar(255.f*alpha));
                    }
                }
                for(int j=0;j<Knots-1;++j) for(int i=0;i<Cross-1;++i){
                    const int a=j*Cross+i,b=a+Cross;
                    for(int k: {a,a+1,b,a+1,b+1,b}) *v++=plume[k];
                }
            }
        }
        node->geometry()->markVertexDataDirty();node->markDirty(QSGNode::DirtyGeometry);
        return node;
    }
private:
    static constexpr int ParticleCount=96,Tail=18;
    struct Trail { std::array<sakura::Vec,Tail+1> p{}; int age=-100,life=40,outlet=0;float grain=.5f; };
    sakura::Fluid f_;
    QVariantList outlets_;
    QTimer timer_;
    std::array<Trail,ParticleCount> trails_{};
    uint32_t seed_=0xb45c31u;
    float fan_=0,aim_=0,temp_=21;
    int steps_=0;
    double lastMs_=0;
    QElapsedTimer stepAge_;
    static constexpr bool longLayered_=true; static constexpr int preset_=3;

    using Density=std::array<float,sakura::Fluid::N>;
    Density density_{}, priorDensity_{};
    static constexpr int gridIndex(int x,int y){return x+y*sakura::Fluid::W;}
    static float densityAt(const Density& d,float x,float y){
        x=std::clamp(x,0.f,float(sakura::Fluid::W-1)-.0001f);
        y=std::clamp(y,0.f,float(sakura::Fluid::H-1)-.0001f);
        const int ax=int(x),ay=int(y);const float fx=x-ax,fy=y-ay;
        return (d[gridIndex(ax,ay)]*(1-fx)+d[gridIndex(ax+1,ay)]*fx)*(1-fy)
              +(d[gridIndex(ax,ay+1)]*(1-fx)+d[gridIndex(ax+1,ay+1)]*fx)*fy;
    }
    void moveDensity(float dt){
        constexpr int W=sakura::Fluid::W,H=sakura::Fluid::H;
        priorDensity_=density_;
        for(int y=1;y<H-1;y++) for(int x=1;x<W-1;x++){
            const int i=gridIndex(x,y);
            if(f_.solid(x,y)){density_[i]=0;continue;}
            const auto v=f_.velocity(x,y), mid=f_.velocity(x-v.x*dt*.5f,y-v.y*dt*.5f);
            density_[i]=densityAt(priorDensity_,x-dt*mid.x,y-dt*mid.y)*(preset_==3 && longLayered_ ? .989f : .962f);
        }
        for(int j=0;j<f_.emitterCount();j++){
            const auto p=f_.emitter(j);
            const float ox=p.x*(W-1),oy=p.y*(H-1);
            const float shift=.7f*std::sin(steps_*.21f+j*1.7f);
            const float surge=.58f+.30f*std::sin(steps_*.36f+j*2.7f)+.12f*std::sin(steps_*.84f-j);
            for(int y=std::max(1,int(oy)-2);y<=std::min(H-2,int(oy)+4);y++)
            for(int x=std::max(1,int(ox)-4);x<=std::min(W-2,int(ox)+5);x++){
                if(f_.solid(x,y))continue;
                const float dx=(x-ox-shift)/.87f,dy=(y-oy-.70f)/1.05f,r=dx*dx+dy*dy;
                if(r<5.f){
                    const int i=gridIndex(x,y);
                    density_[i]=std::min(1.0f,density_[i]+std::exp(-.51f*r)*(.09f+.29f*fan_)*surge);
                }
            }
        }
    }

    float rnd(){seed_^=seed_<<13;seed_^=seed_>>17;seed_^=seed_<<5;return (seed_&0xffffu)/65535.f;}
    void seed(Trail &p){
        const auto start=f_.emitter(p.outlet);
        const sakura::Vec x{start.x+(rnd()-.5f)*.055f,start.y+.018f+(rnd()-.5f)*.026f};
        p.p.fill(x);p.age=0;p.grain=rnd();p.life=p.grain<.50f ? 16+int(rnd()*23) : 100+int(rnd()*95);
    }
    void reset(){
        f_.reset();density_.fill(0);priorDensity_.fill(0);seed_=0xb45c31u;steps_=0;stepAge_.start();
        for(int i=0;i<ParticleCount;i++){trails_[i].outlet=i%f_.emitterCount();seed(trails_[i]);trails_[i].age=-i/7;}
        update();
    }
    void tick(){
        QElapsedTimer t;t.start();
        constexpr float dt=1.f/30.f;
        f_.step(dt,fan_,aim_);
        moveDensity(dt);
        for(auto &p:trails_){
            if(p.age<0){if(++p.age==0)seed(p);continue;}
            if(++p.age>p.life){seed(p);continue;}
            const auto a=p.p[0]; const float x=a.x*(sakura::Fluid::W-1),y=a.y*(sakura::Fluid::H-1);
            const auto v=f_.velocity(x,y), mid=f_.velocity(x+.5f*dt*v.x,y+.5f*dt*v.y);
            const sakura::Vec b{a.x+mid.x*dt/(sakura::Fluid::W-1),a.y+mid.y*dt/(sakura::Fluid::H-1)};
            if(b.x<.025f||b.x>.975f||b.y<.03f||b.y>.975f||f_.obstacle(b.x,b.y)){seed(p);continue;}
            for(int j=Tail;j>0;j--)p.p[j]=p.p[j-1];p.p[0]=b;
        }
        steps_++; stepAge_.restart();
        lastMs_=t.nsecsElapsed()*1e-6;
        update();emit tickChanged();
    }
};





