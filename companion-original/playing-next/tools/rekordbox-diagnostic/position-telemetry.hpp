// SPDX-License-Identifier: MIT
#pragma once
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <optional>
struct CounterTelemetry {
 unsigned samples=0,changes=0,forward=0,backward=0,forwardAccepted=0,backwardAccepted=0,smallSteps=0,largeSteps=0,doubleChanges=0;
 std::int32_t first=0,last=0,minimum=0,maximum=0; double firstTime=0,lastTime=0,minInterval=0,maxInterval=0;
 std::optional<double> firstDouble,lastDouble;
 void observe(std::int32_t value,double time,std::optional<double> candidate={}){
  if(!samples){first=last=minimum=maximum=value;firstTime=lastTime=time;firstDouble=lastDouble=candidate;++samples;return;}
  const double dt=time-lastTime;const auto delta=static_cast<std::int64_t>(value)-last;const auto magnitude=delta<0?-delta:delta;
  if(samples==1){minInterval=maxInterval=dt;}else{minInterval=std::min(minInterval,dt);maxInterval=std::max(maxInterval,dt);}
  if(delta){++changes;if(delta>0)++forward;else ++backward;if(magnitude<10)++smallSteps;else if(dt>0&&dt<=2&&magnitude<=dt*4000+250){if(delta>0)++forwardAccepted;else ++backwardAccepted;}else ++largeSteps;}
  if(candidate&&lastDouble&&*candidate!=*lastDouble)++doubleChanges;
  lastDouble=candidate;last=value;lastTime=time;minimum=std::min(minimum,value);maximum=std::max(maximum,value);++samples;
 }
};
