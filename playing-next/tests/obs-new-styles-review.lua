-- Cross-category review: one reused source versus fresh instances. Synthetic only.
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

obs_data_t* obs_data_create_from_json(const char*);void obs_data_set_obj(obs_data_t*,const char*,obs_data_t*);
]]
local native=ffi.load('obs.dll')
local order={17,25,22,18,26,23,19,27,24,20,28,21,29,30,31,32,33,34}
local source,settings,reference,referenceSettings,probe
local index,step,checks=1,0,0
local longTitle='Midnight Journey Across The City (Extended Original Club Mix) — '..string.rep('Reference title with accents ÁÉÍÓÚ and long names — ',8)
local longArtist='Artist One featuring Artist Two and The Ensemble — '..string.rep('Additional Artist / Special Guest — ',8)
local function check(ok,why)checks=checks+1;assert(ok,why)end
local function family(style)return style>=25 and 4 or style>=22 and 3 or 2 end
local function setInt(d,k,v)native.obs_data_set_int(d,k,v)end
local function setText(d,k,v)native.obs_data_set_string(d,k,v)end
local function defaults(style)
 local d=native.obs_data_create();setInt(d,'preset_family',family(style));setInt(d,'pro_preset',style)
 native.obs_data_set_bool(d,'demo_enabled',true);native.obs_data_set_bool(d,'artwork_enabled',true);native.obs_data_set_bool(d,'twitch_profile_auto',false)
 setText(d,'demo_title','Reference title');setText(d,'demo_artist','Reference artist');setText(d,'demo_image',script_path()..'review-portrait.svg')
 setInt(d,'pro_panel_opacity',0);setInt(d,'pro_light_intensity',0);setInt(d,'pro_hue',0);setInt(d,'normal_duration',100);setInt(d,'normal_pause',0);setInt(d,'title_overflow',1);setInt(d,'artist_overflow',1)
 setInt(d,'text_title_color',4278713491);setInt(d,'text_artist_color',4287880199)
 return d
end
local function capture(which,label)probe.playing_source_test_capture_png(which,'review-'..order[index]..'-'..label..'.png')end
local function choose(props,fam,style)
 setInt(settings,'preset_family',fam);native.obs_property_modified(native.obs_properties_get(props,'preset_family'),settings)
 setInt(settings,'preset_style',style);native.obs_property_modified(native.obs_properties_get(props,'preset_style'),settings)
end
local function prepare(style)
 referenceSettings=defaults(style);reference=native.obs_source_create_private('obs_playing_next_development','Fresh reference',referenceSettings);check(reference~=nil,'Fresh source');native.obs_source_inc_active(reference)
 if not source then settings=defaults(style);source=native.obs_source_create_private('obs_playing_next_development','Reused review source',settings);check(source~=nil,'Reused source');native.obs_source_inc_active(source)end
 -- Deliberately dirty dimensions/offsets before crossing categories.
 setInt(settings,'canvas_width',400);setInt(settings,'canvas_height',720);setInt(settings,'text_offset_x',57);setInt(settings,'text_offset_y',-33)
 local props=native.obs_source_properties(source)
 if index%3==1 then choose(props,1,14);check(native.obs_data_get_int(settings,'canvas_height')==720,'Vertical intermediary')
 elseif index%3==2 then choose(props,0,1);check(native.obs_data_get_int(settings,'pro_preset')==0,'Classic intermediary')end
 choose(props,family(style),style)
 check(native.obs_data_get_int(settings,'pro_preset')==style,'Style selection');check(native.obs_data_get_int(settings,'canvas_width')==1000 and native.obs_data_get_int(settings,'canvas_height')==120,'Geometry not restored')
 check(native.obs_data_get_int(settings,'text_offset_x')==0 and native.obs_data_get_int(settings,'text_offset_y')==0,'Text offset inherited')
 native.obs_properties_destroy(props)
 setText(settings,'demo_title','Reference title');setText(settings,'demo_artist','Reference artist');setText(settings,'demo_image',script_path()..'review-portrait.svg');setInt(settings,'title_overflow',1);setInt(settings,'artist_overflow',1);native.obs_source_update(source,settings)
end
local function releaseReference()
 if reference then native.obs_source_dec_active(reference);native.obs_source_release(reference);reference=nil end
 if referenceSettings then native.obs_data_release(referenceSettings);referenceSettings=nil end
end
local function pulse()
 if not probe then
  local module=ffi.new('obs_module_t*[1]');check(native.obs_open_module(module,script_path()..'obs-playing-next.dll',script_path())==0,'Module open');check(native.obs_init_module(module[0]),'Module init');probe=ffi.load(script_path()..'obs-playing-next.dll')
  for _,kind in ipairs({'portrait','landscape'})do
   local w=kind=='portrait' and 120 or 360;local h=kind=='portrait' and 360 or 120
   local blue=kind=='portrait' and '<rect y="120" width="120" height="120" fill="#247AB5"/>' or '<rect x="120" width="120" height="120" fill="#247AB5"/>'
   local f=assert(io.open(script_path()..'review-'..kind..'.svg','w'));f:write('<svg xmlns="http://www.w3.org/2000/svg" width="'..w..'" height="'..h..'"><rect width="100%" height="100%" fill="#FA3020"/>'..blue..'</svg>');f:close()
  end
 end
 if step==0 then prepare(order[index])
 elseif step==10 then capture(reference,'fresh');capture(source,'reused')
 elseif step==11 then setText(settings,'demo_image',script_path()..'review-landscape.svg');native.obs_source_update(source,settings)
 elseif step==18 then capture(source,'landscape')
 elseif step==19 then setText(settings,'demo_title',longTitle);setText(settings,'demo_artist',longArtist);setInt(settings,'title_overflow',1);setInt(settings,'artist_overflow',1);native.obs_source_update(source,settings)
 elseif step==26 then capture(source,'ellipsis')
 elseif step==27 then setInt(settings,'title_overflow',3);setInt(settings,'artist_overflow',3);native.obs_source_update(source,settings)
 elseif step==34 then capture(source,'autofit')
 elseif step==35 then setInt(settings,'title_overflow',4);setInt(settings,'artist_overflow',4);native.obs_source_update(source,settings)
 elseif step==49 then capture(source,'scroll-a')
 elseif step==65 then capture(source,'scroll-b')
 elseif step==66 then setText(settings,'demo_title','Reference title');setText(settings,'demo_artist','Reference artist');setText(settings,'demo_image',script_path()..'review-portrait.svg');setInt(settings,'title_overflow',1);setInt(settings,'artist_overflow',1);native.obs_source_update(source,settings)
 elseif step==76 then capture(source,'restored')
 elseif step==78 then
  check(native.obs_source_get_width(source)==1000 and native.obs_source_get_height(source)==120,'Final canvas');releaseReference();index=index+1;step=-1
  local f=assert(io.open(script_path()..'review-progress.txt','w'));f:write('completed='..(index-1)..' checks='..checks);f:close()
  if index>#order then
   native.obs_source_dec_active(source);native.obs_source_release(source);source=nil;native.obs_data_release(settings);settings=nil
   f=assert(io.open(script_path()..'styles-review-result.txt','w'));f:write('PASS '..checks..' cross-style checks; 18 styles; 144 GPU captures');f:close();obs.timer_remove(pulse);return
  end
 end
 step=step+1
end
function script_load()obs.timer_add(pulse,150)end
function script_unload()obs.timer_remove(pulse);releaseReference();if source then native.obs_source_dec_active(source);native.obs_source_release(source)end;if settings then native.obs_data_release(settings)end end
