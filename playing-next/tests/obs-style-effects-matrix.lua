-- Real video output, one representative of each new category. Synthetic only.
local obs=obslua
local ffi=require('ffi')
ffi.cdef[[typedef struct obs_module obs_module_t;
int obs_open_module(obs_module_t**,const char*,const char*);bool obs_init_module(obs_module_t*);

typedef struct obs_source obs_source_t;typedef struct obs_data obs_data_t;
typedef struct obs_properties obs_properties_t;typedef struct obs_property obs_property_t;
obs_data_t* obs_data_create(void);void obs_data_release(obs_data_t*);
void obs_data_set_int(obs_data_t*,const char*,int64_t);void obs_data_set_bool(obs_data_t*,const char*,bool);void obs_data_set_string(obs_data_t*,const char*,const char*);int64_t obs_data_get_int(obs_data_t*,const char*);
obs_source_t* obs_source_create_private(const char*,const char*,obs_data_t*);void obs_source_release(obs_source_t*);void obs_source_inc_active(obs_source_t*);void obs_source_dec_active(obs_source_t*);void obs_source_update(obs_source_t*,obs_data_t*);
uint32_t obs_source_get_width(obs_source_t*);uint32_t obs_source_get_height(obs_source_t*);
obs_properties_t* obs_source_properties(obs_source_t*);void obs_properties_destroy(obs_properties_t*);obs_property_t* obs_properties_get(obs_properties_t*,const char*);void obs_properties_apply_settings(obs_properties_t*,obs_data_t*);bool obs_property_modified(obs_property_t*,obs_data_t*);size_t obs_property_list_item_count(obs_property_t*);
void playing_source_test_capture_png(void*,const char*);void playing_source_test_query(void);int playing_source_test_read(char*,int);typedef struct obs_scene obs_scene_t;typedef struct obs_scene_item obs_sceneitem_t;
obs_scene_t* obs_scene_create_private(const char*);obs_source_t* obs_scene_get_source(obs_scene_t*);void obs_scene_release(obs_scene_t*);obs_sceneitem_t* obs_scene_add(obs_scene_t*,obs_source_t*);
obs_source_t* obs_get_output_source(uint32_t);void obs_set_output_source(uint32_t,obs_source_t*);
void playing_source_test_motion_trace(obs_source_t*,bool);

obs_data_t* obs_data_create_from_json(const char*);
]]
local native=ffi.load('obs.dll');local probe,source,settings,scene,original
local styles={34,17,23};local index,step,checks=1,0,0
local function check(ok,why)checks=checks+1;assert(ok,why)end
local function capture(label)probe.playing_source_test_capture_png(source,'effects-'..styles[index]..'-'..label..'.png')end
local function change(style)
 native.obs_data_set_int(settings,'pro_preset',style);native.obs_data_set_int(settings,'preset_family',style>=25 and 4 or style>=22 and 3 or 2)
 native.obs_data_set_int(settings,'pro_hue',0);native.obs_data_set_int(settings,'pro_light_intensity',0);native.obs_source_update(source,settings)
end
local function release()
 if scene then native.obs_set_output_source(0,original);if original then native.obs_source_release(original);original=nil end;native.obs_scene_release(scene);scene=nil end
 if source then native.obs_source_dec_active(source);native.obs_source_release(source);source=nil end
 if settings then native.obs_data_release(settings);settings=nil end
end
local function pulse()
 if not probe then
  local module=ffi.new('obs_module_t*[1]');check(native.obs_open_module(module,script_path()..'obs-playing-next.dll',script_path())==0,'Open');check(native.obs_init_module(module[0]),'Init');probe=ffi.load(script_path()..'obs-playing-next.dll')
  local f=assert(io.open(script_path()..'effects-cover.svg','w'));f:write('<svg xmlns="http://www.w3.org/2000/svg" width="200" height="200"><rect width="200" height="200" fill="#247AB5"/></svg>');f:close()
  settings=native.obs_data_create_from_json('{"demo_enabled":true,"artwork_enabled":true,"twitch_profile_auto":false,"demo_title":"Effects test","demo_artist":"Playing NEXUS","normal_duration":100,"canvas_width":1000,"canvas_height":120,"pro_panel_opacity":0,"preset_family":4,"pro_preset":34,"pro_light_intensity":0}')
  native.obs_data_set_string(settings,'demo_image',script_path()..'effects-cover.svg');source=native.obs_source_create_private('obs_playing_next_development','Style effects',settings);check(source~=nil,'Create');native.obs_source_inc_active(source)
  scene=native.obs_scene_create_private('Style effects output');native.obs_scene_add(scene,source);original=native.obs_get_output_source(0);native.obs_set_output_source(0,native.obs_scene_get_source(scene))
 end
 if step==0 then change(styles[index])
 elseif step==12 then check(native.obs_source_get_width(source)==1000 and native.obs_source_get_height(source)==120,'Dimensions');capture('base')
 elseif step==14 then native.obs_data_set_int(settings,'pro_hue',180);native.obs_source_update(source,settings)
 elseif step==18 then capture('hue')
 elseif step==19 then native.obs_data_set_int(settings,'pro_hue',0);native.obs_data_set_int(settings,'pro_light_intensity',100);native.obs_source_update(source,settings)
 elseif step==24 then capture('light-a');probe.playing_source_test_motion_trace(source,true)
 elseif step==44 then probe.playing_source_test_motion_trace(source,false);capture('light-b');probe.playing_source_test_query()
 elseif step==46 then
  local b=ffi.new('char[262144]');local n=probe.playing_source_test_read(b,262144);check(n>0,'Missing state');local raw=ffi.string(b,n);check(raw:find('"motionEvents"',1,true)~=nil,'No video motion')
  local f=assert(io.open(script_path()..'effects-'..styles[index]..'-motion.json','w'));f:write(raw);f:close()
 elseif step==48 then
  index=index+1;step=-1
  if index>#styles then release();obs.timer_remove(pulse);local f=assert(io.open(script_path()..'style-effects-result.txt','w'));f:write('PASS '..checks..' style effect checks; EDGE/ANALOG/AURA; 12 captures; 3 video traces');f:close();return end
 end
 step=step+1
end
function script_load()obs.timer_add(pulse,100)end
function script_unload()obs.timer_remove(pulse);release()end
