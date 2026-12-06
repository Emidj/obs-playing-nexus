-- Real OBS video-render cadence; fixture source on a private output scene.
local obs=obslua
local ffi=require('ffi')
ffi.cdef[[typedef struct obs_module obs_module_t;typedef struct obs_source obs_source_t;typedef struct obs_data obs_data_t;typedef struct obs_scene obs_scene_t;typedef struct obs_scene_item obs_sceneitem_t;
int obs_open_module(obs_module_t**,const char*,const char*);bool obs_init_module(obs_module_t*);
obs_data_t* obs_data_create_from_json(const char*);void obs_data_release(obs_data_t*);
obs_source_t* obs_source_create_private(const char*,const char*,obs_data_t*);void obs_source_release(obs_source_t*);
obs_scene_t* obs_scene_create_private(const char*);obs_source_t* obs_scene_get_source(obs_scene_t*);void obs_scene_release(obs_scene_t*);obs_sceneitem_t* obs_scene_add(obs_scene_t*,obs_source_t*);
obs_source_t* obs_get_output_source(uint32_t);void obs_set_output_source(uint32_t,obs_source_t*);
void playing_source_test_motion_trace(obs_source_t*,bool);void playing_source_test_query(void);int playing_source_test_read(char*,int);]]
local native=ffi.load('obs.dll');local probe,source,scene,original
local flag=io.open(script_path()..'edge-duotone.flag','r');local selection=flag and 18 or 17;if flag then flag:close()end
local styleFile=io.open(script_path()..'edge-style.txt','r');if styleFile then selection=assert(tonumber(styleFile:read('*a')));styleFile:close()end
local ticks=0
local function release()
 if scene then native.obs_set_output_source(0,original);if original then native.obs_source_release(original);original=nil end;native.obs_scene_release(scene);scene=nil end
 if source then native.obs_source_release(source);source=nil end
end
local function pulse()
 ticks=ticks+1
 if ticks==1 then
  local module=ffi.new('obs_module_t*[1]');assert(native.obs_open_module(module,script_path()..'obs-playing-next.dll',script_path())==0);assert(native.obs_init_module(module[0]))
  probe=ffi.load(script_path()..'obs-playing-next.dll')
  local data=native.obs_data_create_from_json('{"preset_family":'..(selection>=25 and 4 or selection>=22 and 3 or 2)..',"pro_preset":'..selection..',"demo_enabled":true,"demo_title":"Style motion","demo_artist":"Motion fixture","twitch_profile_auto":false,"canvas_width":1000,"canvas_height":120,"pro_panel_opacity":0,"pro_light_intensity":'..(selection>=25 and 65 or selection>=22 and 0 or 65)..'}')
  source=native.obs_source_create_private('obs_playing_next_development','EDGE motion',data);native.obs_data_release(data);assert(source~=nil)
  scene=native.obs_scene_create_private('EDGE motion fixture');native.obs_scene_add(scene,source)
  original=native.obs_get_output_source(0);native.obs_set_output_source(0,native.obs_scene_get_source(scene))
 elseif ticks==8 then probe.playing_source_test_motion_trace(source,true)
 elseif ticks==32 then probe.playing_source_test_motion_trace(source,false);probe.playing_source_test_query()
 elseif ticks==34 then
  local buffer=ffi.new('char[262144]');local size=probe.playing_source_test_read(buffer,262144);assert(size>0,'Missing motion evidence')
  local raw=ffi.string(buffer,size);assert(raw:find('"motionEvents"',1,true),'Source not rendered on video output')
  local f=assert(io.open(script_path()..'edge-motion-trace.json','w'));f:write(raw);f:close()
  release();obs.timer_remove(pulse)
  f=assert(io.open(script_path()..'edge-motion-result.txt','w'));f:write('PASS real video-render motion trace; output restored; sources released');f:close()
 end
end
function script_load()obs.timer_add(pulse,250)end
function script_unload()obs.timer_remove(pulse);release()end
