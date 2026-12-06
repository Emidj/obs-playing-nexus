-- Isolated native renderer checks. Synthetic metadata, no DJ process or account.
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
void playing_source_test_capture_png(void*,const char*);void playing_source_test_query(void);int playing_source_test_read(char*,int);]]
local native=ffi.load('obs.dll')
local flag=io.open(script_path()..'edge-duotone.flag','r');local duotone=flag~=nil;if flag then flag:close()end
local selection=duotone and 18 or 17
local styleFile=io.open(script_path()..'edge-style.txt','r');if styleFile then selection=assert(tonumber(styleFile:read('*a')));styleFile:close()end
local auraNames={'Crystal Bloom','Liquid Harmony','Nexus Flow','Organic Motion','Cloudscape','Sunset Groove','Artistic Pulse','Sakura Dreams','Prism Waves','Infinite Motion'}
local styleName=selection>=25 and auraNames[selection-24] or selection==24 and 'Reel' or selection==23 and 'Vinyl' or selection==22 and 'Cassette' or selection==21 and 'Inverted Tension' or selection==20 and 'Split Capsule' or selection==19 and 'Open Corners' or selection==18 and 'Duotone Cut' or 'Signal Rail'
local source,settings,probe
local stage,ticks,checks=0,0,0
local pending=false
local function check(ok,why) checks=checks+1;assert(ok,why) end
local cases={{640,0},{1000,0},{1600,0},{1000,100},{1000,50}}
local function pulse()
 ticks=ticks+1
 if ticks==1 then
  local module=ffi.new('obs_module_t*[1]')
  check(native.obs_open_module(module,script_path()..'obs-playing-next.dll',script_path())==0,'Module open')
  check(native.obs_init_module(module[0]),'Module init')
  probe=ffi.load(script_path()..'obs-playing-next.dll')
  settings=native.obs_data_create()
  native.obs_data_set_int(settings,'preset_family',selection>=25 and 4 or selection>=22 and 3 or 2);native.obs_data_set_int(settings,'pro_preset',selection)
  native.obs_data_set_bool(settings,'demo_enabled',true);native.obs_data_set_bool(settings,'artwork_enabled',true)
  native.obs_data_set_bool(settings,'twitch_profile_auto',false)
  native.obs_data_set_string(settings,'demo_image',script_path()..'../../obs-playing/djemimas-logo.png')
  if selection>=23 then
   local f=assert(io.open(script_path()..'opaque-cover.svg','w'));f:write('<svg xmlns="http://www.w3.org/2000/svg" width="200" height="200"><rect width="200" height="200" fill="#125D86"/><path d="M0 130C65 80 110 175 200 65V200H0Z" fill="#F17B51"/><path d="M135 0C100 75 190 120 200 110V0Z" fill="#74BDE1"/></svg>');f:close()
   native.obs_data_set_string(settings,'demo_image',script_path()..'opaque-cover.svg')
  end
  native.obs_data_set_string(settings,'demo_title',styleName..(selection>=25 and ' — native AURA preview' or selection>=22 and ' — native ANALOG preview' or ' — native EDGE preview'))
  native.obs_data_set_string(settings,'demo_artist','Playing NEXUS')
  source=native.obs_source_create_private('obs_playing_next_development','EDGE isolated',settings)
  check(source~=nil,'Create EDGE');native.obs_source_inc_active(source)
  local props=native.obs_source_properties(source)
  check(native.obs_property_list_item_count(native.obs_properties_get(props,'preset_family'))==5,'Style categories incomplete')
  native.obs_properties_apply_settings(props,settings)
  check(native.obs_property_list_item_count(native.obs_properties_get(props,'preset_style'))==(selection>=25 and 11 or selection>=22 and 4 or 6),'Style selector incomplete')
  native.obs_data_set_int(settings,'preset_family',1);native.obs_property_modified(native.obs_properties_get(props,'preset_family'),settings)
  native.obs_data_set_int(settings,'preset_style',14);native.obs_property_modified(native.obs_properties_get(props,'preset_style'),settings)
  check(native.obs_data_get_int(settings,'canvas_height')==720,'Vertical geometry not selected')
  native.obs_data_set_int(settings,'preset_family',selection>=25 and 4 or selection>=22 and 3 or 2);native.obs_property_modified(native.obs_properties_get(props,'preset_family'),settings)
  native.obs_data_set_int(settings,'preset_style',selection);native.obs_property_modified(native.obs_properties_get(props,'preset_style'),settings)
  check(native.obs_data_get_int(settings,'pro_preset')==selection and native.obs_data_get_int(settings,'canvas_width')==1000 and native.obs_data_get_int(settings,'canvas_height')==120,'Return to EDGE retained vertical geometry')
  if selection==21 then
   for choice=17,21 do
    native.obs_data_set_int(settings,'canvas_width',400);native.obs_data_set_int(settings,'canvas_height',720)
    native.obs_data_set_int(settings,'text_offset_x',57);native.obs_data_set_int(settings,'text_offset_y',-33)
    native.obs_data_set_int(settings,'preset_style',choice);native.obs_property_modified(native.obs_properties_get(props,'preset_style'),settings)
    check(native.obs_data_get_int(settings,'canvas_width')==1000 and native.obs_data_get_int(settings,'canvas_height')==120,'EDGE switch retained old canvas')
    check(native.obs_data_get_int(settings,'text_offset_x')==0 and native.obs_data_get_int(settings,'text_offset_y')==0,'EDGE switch retained old offsets')
   end
  end
  native.obs_properties_destroy(props)
 end
 if ticks%3==0 then
  probe.playing_source_test_query()
  local buffer=ffi.new('char[8192]');local size=probe.playing_source_test_read(buffer,8192)
  local f=assert(io.open(script_path()..'edge-state-'..ticks..'.json','w'));f:write(ffi.string(buffer,size));f:close()
  if stage>0 and not pending then
   local c=cases[stage]
   check(native.obs_source_get_width(source)==c[1] and native.obs_source_get_height(source)==120,'EDGE canvas')
   probe.playing_source_test_capture_png(source,'edge-'..c[1]..'-opacity'..c[2]..'.png')
   pending=true;return
  end
  if pending then check(ffi.string(buffer,size):match('"capturePixels":(%d+)')~='0','Empty GPU capture');pending=false end
  stage=stage+1
  if stage>#cases then
   native.obs_source_dec_active(source);native.obs_source_release(source);source=nil;native.obs_data_release(settings);settings=nil
   local f=assert(io.open(script_path()..'edge-result.txt','w'));f:write('PASS '..checks..' native style checks; 5 GPU captures');f:close()
   obs.timer_remove(pulse);return
  end
  native.obs_data_set_int(settings,'canvas_width',cases[stage][1]);native.obs_data_set_int(settings,'canvas_height',120)
  native.obs_data_set_int(settings,'pro_panel_opacity',cases[stage][2]);native.obs_source_update(source,settings)
 end
end
function script_load() obs.timer_add(pulse,250) end
function script_unload() obs.timer_remove(pulse);if source then native.obs_source_dec_active(source);native.obs_source_release(source)end;if settings then native.obs_data_release(settings)end end
