#pragma once
#include <algorithm>
#include <array>
#include <cmath>

namespace sakura {
struct Vec { float x=0,y=0; };
class Fluid {
 public:
    static constexpr int W=64,H=48,N=W*H;
    static constexpr float ventX=.50f, ventY=.12f, seatX=.37f, seatY=.68f, seatRx=.135f, seatRy=.155f;
    using Grid=std::array<float,N>;
    Fluid(){ rebuild(); }
    void setSeat(bool on) { if (on!=seat_) {seat_=on;rebuild();reset();} }
    bool seat() const { return seat_; }
    void setEmitters(const std::array<Vec,4>& positions,int count){
        emitterCount_=std::clamp(count,1,4);emitters_=positions;rebuild();reset();
    }
    int emitterCount()const{return emitterCount_;}
    Vec emitter(int index)const{return emitters_[index%emitterCount_];}
    float seatDistance(float x,float y)const{
        auto ellipse=[&](float cx,float rx){float dx=(x-cx)/rx,dy=(y-seatY)/seatRy;return dx*dx+dy*dy;};
        return emitterCount_==1 ? ellipse(seatX,seatRx) : std::min(ellipse(.26f,.148f),ellipse(.74f,.148f));
    }
    void reset(){ u_.fill(0);v_.fill(0); }
    bool solid(int x,int y) const { return x<0 || y<0 || x>=W || y>=H || solid_[idx(x,y)]; }
    bool obstacle(float x,float y) const {

        return seat_ && seatDistance(x,y)<1;
    }
    Vec velocity(float x,float y) const { return {sample(u_,x,y),sample(v_,x,y)}; }

    void step(float dt,float fan,float aim) {
        fan=std::clamp(fan,0.f,1.f); aim=std::clamp(aim,-1.f,1.f);
        dt=std::clamp(dt,.001f,.034f);
        curl_.fill(0);
        const float gain=1.f-std::exp(-dt*13.f);
        const float fade=std::exp(-dt*.42f);

        if(fan>0) for(int s=0;s<emitterCount_;s++){
            const auto o=emitters_[s];
            const float ox=o.x*(W-1),oy=o.y*(H-1);
            const float lane=emitterCount_==1?-.30f:(.50f-o.x)*.24f;
            for(int y=std::max(1,int(oy)-5);y<=std::min(H-2,int(oy)+5);y++)
            for(int x=std::max(1,int(ox)-6);x<=std::min(W-2,int(ox)+7);x++){
                if(solid(x,y)) continue;
                const float dx=(x-ox)/2.4f,dy=(y-oy)/1.75f,r=dx*dx+dy*dy;
                if(r>=6.f)continue;
                const int i=idx(x,y);
                const float k=std::exp(-.53f*r)*gain;
                const float thrust=19.f+90.f*fan;
                u_[i]+=k*((lane+.76f*aim+.13f*dx)*thrust-u_[i]);
                v_[i]+=k*((.92f-.20f*std::abs(aim))*thrust-v_[i]);
            }
        }

        for(int y=1;y<H-1;y++) for(int x=1;x<W-1;x++) {
            const int i=idx(x,y);
            if(solid(x,y)) continue;
            curl_[i]=.5f*((v_[idx(x+1,y)]-v_[idx(x-1,y)])-(u_[idx(x,y+1)]-u_[idx(x,y-1)]));
        }
        // Vorticity confinement accentuates small eddies lost to coarse-grid advection.
        for(int y=2;y<H-2;y++) for(int x=2;x<W-2;x++) {
            const int i=idx(x,y); if(solid(x,y))continue;
            const float gx=std::abs(curl_[idx(x+1,y)])-std::abs(curl_[idx(x-1,y)]);
            const float gy=std::abs(curl_[idx(x,y+1)])-std::abs(curl_[idx(x,y-1)]);
            const float n=std::sqrt(gx*gx+gy*gy)+1e-4f;
            const float turn=std::clamp(curl_[i]*1.1f,-22.f,22.f)*dt/n;
            u_[i]-=gy*turn;v_[i]+=gx*turn;
        }
        project();
        oldU_=u_;oldV_=v_;
        for(int y=1;y<H-1;y++) for(int x=1;x<W-1;x++) {
            const int i=idx(x,y); if(solid(x,y))continue;
            float xx=x-dt*oldU_[i], yy=y-dt*oldV_[i];
            // Find the last safe portion of a backtrace so it cannot pass a seat wall.
            for(int j=0;j<4 && solid(int(std::round(xx)),int(std::round(yy)));j++) {
                xx=(xx+x)*.5f; yy=(yy+y)*.5f;
            }
            u_[i]=sample(oldU_,xx,yy)*fade;
            v_[i]=sample(oldV_,xx,yy)*fade;
        }
        project();
    }
 private:
    bool seat_=true;
    int emitterCount_=1;
    std::array<Vec,4> emitters_{{{ventX,ventY},{},{},{}}};
    std::array<bool,N> solid_{};
    Grid u_{},v_{}, oldU_{},oldV_{},pressure_{},divergence_{},curl_{};
    static constexpr int idx(int x,int y){return x+y*W;}
    void rebuild(){
       for(int y=0;y<H;y++) for(int x=0;x<W;x++)
          solid_[idx(x,y)]=x==0||x==W-1||y==0||y==H-1||obstacle(float(x)/(W-1),float(y)/(H-1));
    }
    float sample(const Grid& g,float x,float y)const {
        x=std::clamp(x,0.f,float(W-1)-.0001f); y=std::clamp(y,0.f,float(H-1)-.0001f);
        const int ax=int(x),ay=int(y);const float fx=x-ax,fy=y-ay;
        return (g[idx(ax,ay)]*(1-fx)+g[idx(ax+1,ay)]*fx)*(1-fy)
             +(g[idx(ax,ay+1)]*(1-fx)+g[idx(ax+1,ay+1)]*fx)*fy;
    }
    void project(){
       pressure_.fill(0);
       for(int y=1;y<H-1;y++)for(int x=1;x<W-1;x++){
          const int i=idx(x,y);
          if(solid(x,y)){u_[i]=v_[i]=0;continue;}
          divergence_[i]=.5f*((u_[idx(x+1,y)]-u_[idx(x-1,y)])+(v_[idx(x,y+1)]-v_[idx(x,y-1)]));
       }
       for(int n=0;n<11;n++)for(int y=1;y<H-1;y++)for(int x=1;x<W-1;x++){
          if(solid(x,y))continue;
          float s=0;int k=0;
          if(!solid(x-1,y)){s+=pressure_[idx(x-1,y)];k++;}
          if(!solid(x+1,y)){s+=pressure_[idx(x+1,y)];k++;}
          if(!solid(x,y-1)){s+=pressure_[idx(x,y-1)];k++;}
          if(!solid(x,y+1)){s+=pressure_[idx(x,y+1)];k++;}
          const int i=idx(x,y);
          pressure_[i]=k?(s-divergence_[i])/k:0;
       }
       for(int y=1;y<H-1;y++)for(int x=1;x<W-1;x++){
          const int i=idx(x,y);if(solid(x,y)) continue;
          const float p=pressure_[i];
          u_[i]-=.5f*((solid(x+1,y)?p:pressure_[idx(x+1,y)])-(solid(x-1,y)?p:pressure_[idx(x-1,y)]));
          v_[i]-=.5f*((solid(x,y+1)?p:pressure_[idx(x,y+1)])-(solid(x,y-1)?p:pressure_[idx(x,y-1)]));
          if((u_[i]>0&&solid(x+1,y))||(u_[i]<0&&solid(x-1,y)))u_[i]=0;
          if((v_[i]>0&&solid(x,y+1))||(v_[i]<0&&solid(x,y-1)))v_[i]=0;
       }
    }
};
}