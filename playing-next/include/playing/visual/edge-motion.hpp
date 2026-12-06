// SPDX-License-Identifier: MIT
#pragma once
#include <cstdint>
#include <cmath>
namespace playing::visual {
// Render-clock phase: one sample per OBS video timestamp. No timer or raster work.
class EdgeMotionClock final {
public:
    double sample(std::uint64_t videoNs,int speed) noexcept {
        if(sampled_&&videoNs>lastNs_)phase_=std::fmod(phase_+double(videoNs-lastNs_)/6000000000.0*speed/100.0,1.0);
        if(!sampled_||videoNs>=lastNs_)lastNs_=videoNs;
        sampled_=true;return phase_;
    }
    void pause() noexcept {sampled_=false;}
    double phase() const noexcept {return phase_;}
private:
    std::uint64_t lastNs_=0;double phase_=0;bool sampled_=false;
};
}
