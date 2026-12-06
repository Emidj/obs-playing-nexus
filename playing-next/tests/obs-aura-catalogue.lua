-- Isolated complete AURA catalogue. Private source/output only; no accounts or DJ.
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
]]
local native=ffi.load('obs.dll')
local names={'Crystal Bloom','Liquid Harmony','Nexus Flow','Organic Motion','Cloudscape','Sunset Groove','Artistic Pulse','Sakura Dreams','Prism Waves','Infinite Motion'}
local f=assert(io.open(script_path()..'aura-mode.txt','r'));local motion=tonumber(f:read('*a'))>0;f:close()
local probe,source,settings,scene,original
local style,step,case,checks=25,0,1,0
local cases={{640,0,0},{1000,0,0},{1600,0,0},{1000,100,0},{1000,50,0},{1000,0,180}}
local function check(ok,why)checks=checks+1;assert(ok,why)end
local function release()
 if scene then native.obs_set_output_source(0,original);if original then native.obs_source_release(original);original=nil end;native.obs_scene_release(scene);scene=nil end
 if source then native.obs_source_dec_active(source);native.obs_source_release(source);source=nil end
 if settings then native.obs_data_release(settings);settings=nil end
end
local function readState()
 probe.playing_source_test_query();local buffer=ffi.new('char[262144]');local size=probe.playing_source_test_read(buffer,262144);check(size>0,'Missing AURA state');return ffi.string(buffer,size)
end
local function create()
 settings=native.obs_data_create();native.obs_data_set_int(settings,'preset_family',4);native.obs_data_set_int(settings,'pro_preset',style)
 native.obs_data_set_bool(settings,'demo_enabled',true);native.obs_data_set_bool(settings,'artwork_enabled',true);native.obs_data_set_bool(settings,'twitch_profile_auto',false)
 native.obs_data_set_string(settings,'demo_image',script_path()..'opaque-aura.svg');native.obs_data_set_string(settings,'demo_title',names[style-24]);native.obs_data_set_string(settings,'demo_artist','Playing NEXUS')
 native.obs_data_set_int(settings,'pro_light_intensity',motion and 65 or 0);native.obs_data_set_int(settings,'pro_panel_opacity',0)
 source=native.obs_source_create_private('obs_playing_next_development','AURA isolated',settings);check(source~=nil,'Create AURA');native.obs_source_inc_active(source)
 if motion then scene=native.obs_scene_create_private('AURA output fixture');native.obs_scene_add(scene,source);original=native.obs_get_output_source(0);native.obs_set_output_source(0,native.obs_scene_get_source(scene))
 else
  local props=native.obs_source_properties(source);check(native.obs_property_list_item_count(native.obs_properties_get(props,'preset_family'))==5,'Category list');native.obs_properties_apply_settings(props,settings)
  check(native.obs_property_list_item_count(native.obs_properties_get(props,'preset_style'))==11,'AURA list')
  native.obs_data_set_int(settings,'preset_family',1);native.obs_property_modified(native.obs_properties_get(props,'preset_family'),settings);native.obs_data_set_int(settings,'preset_style',14);native.obs_property_modified(native.obs_properties_get(props,'preset_style'),settings)
  check(native.obs_data_get_int(settings,'canvas_height')==720,'Vertical geometry')
  native.obs_data_set_int(settings,'preset_family',4);native.obs_property_modified(native.obs_properties_get(props,'preset_family'),settings);native.obs_data_set_int(settings,'preset_style',style);native.obs_property_modified(native.obs_properties_get(props,'preset_style'),settings)
  check(native.obs_data_get_int(settings,'pro_preset')==style and native.obs_data_get_int(settings,'canvas_width')==1000 and native.obs_data_get_int(settings,'canvas_height')==120,'AURA geometry restoration');native.obs_properties_destroy(props)
 end
end
local function pulse()
 if not probe then
  local module=ffi.new('obs_module_t*[1]');check(native.obs_open_module(module,script_path()..'obs-playing-next.dll',script_path())==0,'Module open');check(native.obs_init_module(module[0]),'Module init');probe=ffi.load(script_path()..'obs-playing-next.dll')
  local out=assert(io.open(script_path()..'opaque-aura.svg','w'));out:write('<svg xmlns="http://www.w3.org/2000/svg" width="200" height="200"><rect width="200" height="200" fill="#125D86"/><path d="M0 130C65 80 110 175 200 65V200H0Z" fill="#F17B51"/><path d="M135 0C100 75 190 120 200 110V0Z" fill="#74BDE1"/></svg>');out:close()
 end
 if not source then create() end
 if motion then
  if step==8 then probe.playing_source_test_motion_trace(source,true);probe.playing_source_test_capture_png(source,'aura-motion-'..style..'-a.png')
  elseif step==20 then probe.playing_source_test_capture_png(source,'aura-motion-'..style..'-b.png')
  elseif step==32 then probe.playing_source_test_motion_trace(source,false);probe.playing_source_test_query()
  elseif step==34 then
   local raw=readState();check(raw:find('"motionEvents"',1,true)~=nil,'No motion events');local out=assert(io.open(script_path()..'aura-motion-'..style..'.json','w'));out:write(raw);out:close();release();style=style+1;step=-1
  end
 else
  local c=cases[case]
  if step==0 then native.obs_data_set_int(settings,'canvas_width',c[1]);native.obs_data_set_int(settings,'canvas_height',120);native.obs_data_set_int(settings,'pro_panel_opacity',c[2]);native.obs_data_set_int(settings,'pro_hue',c[3]);native.obs_source_update(source,settings)
  elseif step==3 then check(native.obs_source_get_width(source)==c[1] and native.obs_source_get_height(source)==120,'Canvas');probe.playing_source_test_capture_png(source,'aura-'..style..'-'..c[1]..'-opacity'..c[2]..'-hue'..c[3]..'.png')
  elseif step==5 then local raw=readState();check(raw:match('"capturePixels":(%d+)')~='0','Empty capture');case=case+1;step=-1;if case>#cases then release();case=1;style=style+1 end end
 end
 local progress=assert(io.open(script_path()..'aura-progress.txt','w'));progress:write('completed='..(style-25)..' checks='..checks);progress:close()
 if style>34 then release();obs.timer_remove(pulse);local out=assert(io.open(script_path()..'aura-result.txt','w'));out:write('PASS '..checks..' native AURA catalogue checks; 10 styles');out:close();return end
 step=step+1
end
function script_load()obs.timer_add(pulse,250)end
function script_unload()obs.timer_remove(pulse);release()end
