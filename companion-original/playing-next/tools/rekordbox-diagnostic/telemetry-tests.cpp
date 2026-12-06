#include "position-telemetry.hpp"
#include <iostream>
#include <stdexcept>
int main(){unsigned n=0;auto check=[&](bool ok){if(!ok)throw std::runtime_error("telemetry mismatch");++n;};try{
 CounterTelemetry up;up.observe(0,0);up.observe(100,.1);up.observe(200,.2);check(up.forwardAccepted==2&&up.backwardAccepted==0);check(up.first==0&&up.last==200&&up.samples==3);
 CounterTelemetry down;down.observe(1000,0);down.observe(900,.1);down.observe(800,.2);check(down.backwardAccepted==2&&down.forwardAccepted==0);
 CounterTelemetry stopped;stopped.observe(0,0,0);stopped.observe(0,.1,100);check(stopped.changes==0&&stopped.doubleChanges==1);
 CounterTelemetry seek;seek.observe(0,0);seek.observe(100000,.1);check(seek.largeSteps==1&&seek.forwardAccepted==0);
 CounterTelemetry small;small.observe(0,0);small.observe(1,.1);check(small.smallSteps==1&&small.forwardAccepted==0);
 std::cout<<n<<" counter-telemetry classification checks\n";return 0;}catch(const std::exception &e){std::cerr<<e.what()<<'\n';return 1;}}
