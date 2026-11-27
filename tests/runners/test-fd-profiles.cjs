// Focused disk/UI mock. Executes selected production Squirrel functions through
// a small syntax adapter; it does not compile Squirrel or prove native gameplay.
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const root = path.resolve(__dirname, '../..');
const testing = path.join(root, '.fd-preparation/testing');
const temp = path.join(testing, `profile-mock-${Date.now()}`);
const reportDir = path.join(root, '.fd-preparation/test-results/fd-profiles-2026-10-28');
const mod = 'R2NorthstarSoloFD/mods/Local.FDRoguelike/mod/scripts/vscripts';
const solo = 'R2NorthstarSoloFD/mods/Local.FDSolo/mod/scripts/vscripts/fd_solo.nut';
const checks = [];
const hash = bytes => crypto.createHash('sha256').update(bytes).digest('hex');
const liveSaves = path.join(root, 'R2NorthstarSoloFD/save_data/Local.FDRoguelike');
const saveHashes = () => fs.existsSync(liveSaves) ? Object.fromEntries(fs.readdirSync(liveSaves).filter(n => fs.statSync(path.join(liveSaves,n)).isFile()).map(n => [n, hash(fs.readFileSync(path.join(liveSaves,n)))])) : {};
const before = saveHashes();

function source(name) { return fs.readFileSync(path.join(temp, name), 'utf8').replace(/\r/g, ''); }
// Separate implementation avoids any interpretation of braces in comments.
function closeAt(s, start, open, close) {
  let depth=0, quote=false, escaped=false;
  for(let i=start;i<s.length;i++) {
    const c=s[i];
    if(quote) { if(escaped) escaped=false; else if(c==='\\') escaped=true; else if(c==='"') quote=false; continue; }
    if(c==='"') {quote=true;continue;}
    if(c===open) depth++;
    if(c===close && --depth===0) return i;
  }
  throw Error('Unclosed source construct');
}
function fn(s, name) {
  s=s.replace(/\/\/[^\n]*/g,'');
  const start=s.search(new RegExp('\\b(?:bool|void|int|string|float|table|array<[^>]+>) function '+name+'\\('));
  assert(start>=0, `Missing production function ${name}`);
  const brace=s.indexOf('{',start);
  return s.slice(start,closeAt(s,brace,'{','}')+1);
}
const type='(?:array<[^>]+>|table(?:<[^>]+>)?|string|bool|int|float|var|entity|asset|DialogData)';
function adapt(s) {
  s=s.replace(/#if SERVER\s*([\s\S]*?)#else\s*([\s\S]*?)#endif/g,'$2');
  s=s.replace(/^\s*#.*$/gm,'').replace(/\bexpect\s+(?:array<[^>]+>|table|string|int|float|bool)\s*/g,'');
  s=s.replace(/\$(?=")/g,'');
  s=s.replace(/\b(?:bool|void|int|string|float|table) function\b/g,'function');
  // Function and closure parameters, including Squirrel's explicit captures.
  s=s.replace(/function\s*\w*\s*\([^)]*\)/g, p => p.replace(new RegExp('\\b'+type+'\\s+(?=\\w)','g'),''));
  s=s.replace(/\)\s*:\s*\([^)]*\)\s*\{/g,') {');
  for(let start=s.indexOf('foreach'); start>=0; start=s.indexOf('foreach',start+1)) {
    const open=s.indexOf('(',start), close=closeAt(s,open,'(',')');
    const header=s.slice(open+1,close), split=header.indexOf(' in ');
    assert(split>=0,'Unsupported foreach syntax');
    const names=header.slice(0,split).replace(new RegExp('\\b'+type+'\\s+','g'),'').split(',').map(n=>n.trim());
    const iterable=header.slice(split+4);
    const replacement=names.length===2 ? `for (const [${names.join(',')}] of sqEntries(${iterable}))` : `for (const ${names[0]} of sqValues(${iterable}))`;
    s=s.slice(0,start)+replacement+s.slice(close+1);
  }
  s=s.replace(new RegExp('(^[ \\t]*)(?:table|DialogData) (\\w+)[ \\t]*$','gm'),'$1let $2 = {}');
  s=s.replace(new RegExp('\\b(?:local|'+type+')\\s+(?=\\w)','g'),'let ');
  s=s.replace(/\btypeof\s+([a-zA-Z_]\w*(?:(?:\.\w+)|(?:\[[^\]\n]+\]))*)/g,'sqType($1)');
  s=s.replace(/\b(?:waitthread|thread)\s+/g,'').replace(/\bwait\s+[\d.]+/g,'');
  s=s.replace(/<-/g,'=').replace(/catch\s*\(\s*ex\s*\)/g,'catch(ex)');
  s=s.replace(/\b(slot|path)\[i\]/g,'$1.charCodeAt(i)');
  // Convert table literals while preserving argument defaults and assignments.
  const tokens=s.match(/"(?:\\.|[^"\\])*"|\s+|[A-Za-z_]\w*|\d+(?:\.\d+)?|==|!=|<=|>=|\+\+|--|&&|\|\||[^\s]/g)||[];
  const braces=[]; let prev='', prev2='';
  s=tokens.map(t=>{
    if(/^\s+$/.test(t)) return t;
    let out=t;
    if(t==='{') braces.push(['=','return','(', '[', ','].includes(prev));
    else if(t==='}') braces.pop();
    else if(t==='=' && braces.at(-1) && /^[A-Za-z_]\w*$/.test(prev) && ['{',','].includes(prev2)) out=':';
    prev2=prev; prev=t; return out;
  }).join('');
  return s;
}

try {
  fs.mkdirSync(temp,{recursive:true}); fs.mkdirSync(reportDir,{recursive:true});
  const files=[`${mod}/fd_rl_profiles.nut`,`${mod}/fd_rl_storage.nut`,`${mod}/fd_rl_profile.nut`,`${mod}/fd_rl_progression.nut`,`${mod}/fd_rl_mortar.nut`,`${mod}/fd_rl_server.nut`,`${mod}/fd_rl_client.nut`,solo];
  for(const name of files) {fs.mkdirSync(path.dirname(path.join(temp,name)),{recursive:true});fs.copyFileSync(path.join(root,name),path.join(temp,name));}
  const profiles=source(`${mod}/fd_rl_profiles.nut`), storage=source(`${mod}/fd_rl_storage.nut`), profile=source(`${mod}/fd_rl_profile.nut`), progression=source(`${mod}/fd_rl_progression.nut`);
  const fields=JSON.parse('{'+progression.split('fdrlProfileFieldTypes')[1].split('{')[1].split('}')[0].replace(/\["([^"\]]+)"\]\s*=/g,'"$1":').replace(/,\s*$/,'')+'}');
  const paths=JSON.parse(fn(progression,'FDRL_ProgressionPaths').match(/return (\[[\s\S]*\])/)[1]);
  const disk=path.join(temp,'save_data');fs.mkdirSync(disk);
  const state={slot:'legacy', time:0, connected:false, launchBusy:false, pending:false, failedWrite:'', dialogs:[], applyFailure:false, seq:100, capacity:4, menus:['MainMenu'], shown:'MainMenu'};
  const context=vm.createContext({console, Buffer, Math, Error, state, paths, fields,
    fdrlStorageBusy:{}, fdrlStorageSerial:0, fdrlProfileResolvedTypes:{},fdrlProfileFieldTypes:fields,
    fdrlProfileSlots:{catalog:{schema:1,active:'',entries:[]},ready:false,busy:false,error:''},
    fdrlLobbyProfile:{ready:true,applying:false,error:''},fdrlProfileView:{},fdrlProgressionUIReady:false,fdrlPilotUIReady:false,fdrlTitanUIReady:false,fdrlPilotCacheReady:null,fdrlTitanCacheReady:null,fdrlPilotCacheSerial:0,
    FDRL_PROFILE_TYPES:['ion','scorch','northstar','ronin','tone','legion','vanguard','archon','brute4'],FDRL_TYPES:['ion','scorch','northstar','ronin','tone','legion','vanguard','archon','brute4'],MAX_GEN:100,FDRL_PROFILE_ITEM_MAX_GEN:99,
    GetConVarString:()=>state.slot,SetConVarString:(_n,v)=>state.slot=v,GetConVarBool:()=>false,
    NSDoesFileExist:p=>fs.existsSync(path.join(disk,p)),
    NSLoadJSONFile:(p,ok,fail)=>{try{ok(context.DecodeJSON(fs.readFileSync(path.join(disk,p),'utf8')));}catch{fail();}},
    NSSaveJSONFile:(p,data)=>{if(p===state.failedWrite)throw Error('Injected write failure'); fs.writeFileSync(path.join(disk,p),JSON.stringify(data));},
    Time:()=>++state.time, WaitFrame:()=>{}, print:()=>{},
    endCallbacks:[], OnThreadEnd:null,
    FDRL_HexEncode:s=>Buffer.from(s).toString('hex'),FDRL_HexDecode:s=>Buffer.from(s,'hex').toString(),
    EncodeJSON:JSON.stringify,DecodeJSON:JSON.parse,
    IsConnected:()=>state.connected,FDSolo_ProfileSelectionBusy:()=>state.launchBusy,FDRL_LobbySavePending:()=>state.pending,
    FDRL_RunMetadataValid:d=>d&&typeof d.unfinished==='boolean',FDFW_ValidSnapshot:()=>true,FDRL_RunReportValid:()=>true,
    GetDataTable:p=>p,GetDataTableColumnByName:(_p,c)=>c,
    GetDatatableRowCount:p=>p.includes('fd_titan')?24:p.includes('pilot_weapons')?2:1,
    GetDataTableInt:(p,r)=>r>0?0:p.includes('fd_titan')?440:p.includes('player')?2500:p.includes('titan')?500:p.includes('faction')?100:400,
    GetDataTableString:(_p,r,c)=>c==='type'?(r?'PILOT_SECONDARY':'PILOT_PRIMARY'):'normal',
    RandomIntRange:()=>++state.seq,minint:Math.min,maxint:Math.max,int:Math.trunc,float:Number,string:String,ceil:Math.ceil,
    GetElementsByClassname:()=>vm.runInContext(`Array(${state.capacity})`,context),GetMenu:x=>x,GetActiveMenu:()=>state.menus.at(-1),IsDialog:menu=>menu==="Dialog",FDRL_ProfileOpenInput:()=>{},
    IsMenuInMenuStack:menu=>state.menus.includes(menu),
    CloseActiveMenu:(_cancelled, reopen=true)=>{state.menus.pop();state.shown=reopen?state.menus.at(-1):null;},
    AddDialogButton:(data,label,callback)=>{(data.buttons??=[]).push({label,callback});},AddDialogFooter:()=>{},OpenDialog:data=>{assert(data.buttons.length<=state.capacity,'Native dialog capacity exceeded');state.dialogs.push(data);},CloseAllDialogs:()=>{},
    Progression_SetPreference:v=>state.progression=v,FDRL_ClearSessionUI:()=>{},
    FDRL_ApplyLocalLoadouts:encoded=>{if(state.applyFailure)throw Error('Injected apply failure');state.applied=JSON.parse(Buffer.from(encoded,'hex').toString());},
    FDRL_ApplyLocalCustomXP:encoded=>state.customXP=JSON.parse(Buffer.from(encoded,'hex').toString()),FDSolo_ProfileChanged:()=>state.changed=true
  });
  context.OnThreadEnd=cb=>context.endCallbacks.push(cb);
  vm.runInContext(`
    Object.defineProperty(Object.prototype,'len',{value:function(){return Object.keys(this).length}});
    Object.defineProperty(String.prototype,'len',{value:function(){return this.length}});
    Object.defineProperty(Array.prototype,'append',{value:function(v){this.push(v)}});
    Object.defineProperty(Array.prototype,'contains',{value:function(v){return this.includes(v)}});
    Object.defineProperty(String.prototype,'find',{value:function(v){const i=this.indexOf(v);return i<0?null:i}});
    function sqType(v){return Array.isArray(v)?'array':v===null?'null':typeof v==='object'?'table':typeof v==='number'?(Number.isInteger(v)?'int':'float'):typeof v==='boolean'?'bool':typeof v}
    function sqEntries(v){return Object.entries(v).map(([k,x])=>[Array.isArray(v)?Number(k):k,x])}
    function sqValues(v){return Array.isArray(v)?v:Object.values(v)}
    function DecodeJSON(s){return JSON.parse(s)}
    function EncodeJSON(v){return JSON.stringify(v)}
  `,context);
  // Test objects must be created in the same realm as the adapted source.
  context.fdrlStorageBusy=vm.runInContext('({})',context);
  context.fdrlProfileSlots=vm.runInContext('({catalog:{schema:1,active:"",entries:[]},ready:false,busy:false,error:""})',context);
  Object.assign(context.fdrlProfileSlots,{menu:'Profiles',nameMenu:'Name',draft:'',selected:0});
  context.FDRL_ProgressionPaths=()=>vm.runInContext(JSON.stringify(paths),context);
  context.FDRL_ProfilePaths=()=>context.FDRL_ProgressionPaths();
  const load=(s,names)=>names.forEach(name=>{const js=adapt(fn(s,name));try{vm.runInContext(js,context,{filename:name+'.adapted.js'});}catch(e){fs.writeFileSync(path.join(reportDir,`${name}.failed.js`),js);throw e;}});
  load(progression,['FDRL_ProfileFieldType']);
  load(profile,['FDRL_EmptyProfile','FDRL_ProfileFieldValid','FDRL_ProfileValid','FDRL_LobbyLoadoutPath','FDRL_LobbyApplying','FDRL_ApplySelectedProfile']);
  load(profiles,['FDRL_ProfileSlotValid','FDRL_ProfileCatalogValid','FDRL_ProfileIsMaxed','FDRL_ProfileCosmeticField','FDRL_ProfileXPTableTotal','FDRL_FreshProgression','FDRL_NewLocalProfile','FDRL_ProfilesReady','FDRL_ProfileSelectionName','FDRL_ProfilesInitialize','FDRL_ProfileMenuAvailable','FDRL_FirstProfileChoice','FDRL_CreateProfileDialog','FDRL_CreateProfileChoice','FDRL_ProfileMenuError','FDRL_DefaultProfileName','FDRL_ProfileCleanName','FDRL_ProfileNameValid','FDRL_CreateProfile','FDRL_SelectProfile','FDRL_RenameProfile','FDRL_ActivateProfile']);
  load(storage,['FDRL_StorageBusy','FDRL_JSONEqual','FDRL_ReadRecord','FDRL_VerifiedWrite','FDRL_EnvelopeValid','FDRL_StoreBase','FDRL_StoreLoad','FDRL_StoreSave','FDRL_StoreSaveLocked','FDRL_FinishPath','FDRL_StoreFinish','FDRL_FinishRecordValid']);
  load(profiles,['FDRL_ProfileReturn','FDRL_ConfirmDeleteProfile','FDRL_SelectedProfileSlot']);
  const call=(name,...args)=>{try{return context[name](...args);}finally{context.endCallbacks.splice(0).reverse().forEach(cb=>cb());}};
  const check=(name,test)=>{test();checks.push(name);};
  const copy=v=>JSON.parse(JSON.stringify(v));
  const makeRun=(identity,wave)=>vm.runInContext(`({identity:${JSON.stringify(identity)},unfinished:true,wave:${wave}})`,context);
  check('Safe slot names and separate legacy/new paths',()=>{
    for(const s of ['../x','p/1','p..','p','', 'p1\\evil'])assert.equal(call('FDRL_ProfileSlotValid',s),false);
    assert.equal(call('FDRL_StoreBase','profile','legacy'),'fd_profile_v1');
    assert.notEqual(call('FDRL_StoreBase','profile','p1'),call('FDRL_StoreBase','profile','p2'));
  });
  check('Fresh install asks before creating a progression profile',()=>{
    assert(call('FDRL_ProfilesInitialize'));assert.equal(context.fdrlProfileSlots.catalog.entries.length,0);assert.equal(state.slot,'');
    call('FDRL_FirstProfileChoice');assert.equal(state.dialogs.at(-1).header,'CHOOSE YOUR FIRST PROFILE');assert.equal(state.dialogs.at(-1).buttons.length,2);
    assert.equal(call('FDRL_SelectedProfileSlot'),'');
  });
  check('Completing the name form reopens its frontend in every profile flow',()=>{
    for(const menus of [['MainMenu','Name'],['MainMenu','FD setup','Name'],['MainMenu','FD setup','Profiles','Name']]){
      state.menus=[...menus];
      state.shown='Name';
      call('FDRL_ProfileReturn');
      const frontend=menus.includes('FD setup')?'FD setup':'MainMenu';
      assert.equal(state.menus.at(-1),frontend);
      assert.equal(state.shown,frontend);
    }
    state.menus=['MainMenu'];
  });
  check('Fully maxed creation: all nine Aegis values, normal credits, zero match stats',()=>{
    call('FDRL_CreateProfile',true,'  Maxed test  ');assert.equal(context.fdrlProfileSlots.catalog.entries.length,1);
    assert.equal(call('FDRL_ProfileSelectionName'),'Maxed test');
    assert(call('FDRL_ProfilesReady'));const p=call('FDRL_StoreLoad','profile').payload;
    assert(Object.values(p.aegis).every(x=>x===440));assert.equal(p.creation,'maxed');assert.equal(p.customXP['#DEFAULT_TITAN_1'],49500);
    const fresh=call('FDRL_FreshProgression',true);
    assert.equal(fresh.credits,20);assert.equal(fresh.xp,2500);assert.equal(fresh.gen,100);
    assert.equal(fresh['pilotWeapons[0].weaponXP'],39600);assert.equal(fresh['fdStats.normalWins'],0);assert.equal(fresh['gameStats.gamesCompletedTotal'],0);
    assert.equal(fresh['pilotWeapons[0].unlockedMods'],-1);assert.equal(fresh['fdTitanXP[vanguard]'],440);
  });
  const maxSlot=state.slot, maxIdentity=call('FDRL_StoreLoad','profile').identity;
  check('Normal profile has independent starting progression and run',()=>{
    assert(call('FDRL_StoreSave','run','maxrun',makeRun('maxrun',3)));
    call('FDRL_CreateProfile',false);assert.notEqual(state.slot,maxSlot);
    assert(Object.values(call('FDRL_StoreLoad','profile').payload.aegis).every(x=>x===0));assert(call('FDRL_StoreLoad','run',true).absent);
    const fresh=call('FDRL_FreshProgression',false);assert.equal(fresh.xp,0);assert.equal(fresh.gen,1);assert.equal(fresh.credits,20);
  });
  const normalSlot=state.slot;
  check('Delete confirmation names and captures the selected inactive slot',()=>{
    const deleted=[];
    context.FDRL_DeleteProfile=slot=>deleted.push(slot);
    state.menus=['MainMenu','FD setup','Profiles'];
    call('FDRL_ConfirmDeleteProfile');
    const confirmation=state.dialogs.at(-1);
    assert.match(confirmation.message,/"Maxed test"/);
    assert.equal(confirmation.buttons[0].label,'#CANCEL');
    confirmation.buttons[0].callback();
    assert.deepEqual(deleted,[]);
    context.fdrlProfileSlots.selected=1;
    confirmation.buttons[1].callback();
    assert.deepEqual(deleted,[maxSlot]);
    context.fdrlProfileSlots.selected=0;
    state.menus=['MainMenu'];
    assert.equal(state.slot,normalSlot);
  });
  check('Switching restores the matching checkpoint; finished runs stay isolated',()=>{
    assert(call('FDRL_StoreSave','run','normalrun',makeRun('normalrun',1)));
    call('FDRL_SelectProfile',maxSlot);assert.equal(state.slot,maxSlot,context.fdrlProfileSlots.error);assert.equal(call('FDRL_StoreLoad','run',true).payload.wave,3);
    assert(call('FDRL_StoreFinish','maxrun'));assert.equal(call('FDRL_StoreLoad','run',true).payload.unfinished,false);
    call('FDRL_SelectProfile',normalSlot);assert.equal(call('FDRL_StoreLoad','run',true).payload.unfinished,true);assert.equal(call('FDRL_StoreLoad','run',true).payload.wave,1);
  });
  check('Late profile packet cannot overwrite another identity',()=>{
    const old=copy(call('FDRL_StoreLoad','profile').payload);
    assert.equal(call('FDRL_StoreSave','profile',maxIdentity,call('FDRL_NewLocalProfile',maxIdentity,true)),false);
    assert.deepEqual(copy(call('FDRL_StoreLoad','profile').payload),old);
  });
  check('Switch is blocked while connected, launching, or saving loadouts',()=>{
    for(const flag of ['connected','launchBusy','pending']){state[flag]=true;call('FDRL_SelectProfile',maxSlot);assert.equal(state.slot,normalSlot);state[flag]=false;}
  });
  check('Failed catalog write retains selection and both progression records',()=>{
    state.failedWrite='fd_profiles_v1.head.json';call('FDRL_SelectProfile',maxSlot);state.failedWrite='';assert.equal(state.slot,normalSlot);
    assert.equal(call('FDRL_StoreLoad','profiles').payload.active,normalSlot);
    assert(call('FDRL_StoreLoad','profile',false,maxSlot).ok);assert(call('FDRL_StoreLoad','profile',false,normalSlot).ok);
    call('FDRL_SelectProfile',normalSlot);assert.equal(context.fdrlProfileSlots.error,'');
  });
  check('Corrupt selected profile is rejected without resetting it',()=>{
    const base=call('FDRL_StoreBase','profile',maxSlot), head=JSON.parse(fs.readFileSync(path.join(disk,base+'.head.json')));
    const file=path.join(disk,base+'.'+head.slot+'.json'), saved=fs.readFileSync(file);fs.writeFileSync(file,'broken');
    call('FDRL_SelectProfile',maxSlot);assert.equal(state.slot,normalSlot);assert.equal(fs.readFileSync(file,'utf8'),'broken');fs.writeFileSync(file,saved);
    call('FDRL_SelectProfile',normalSlot);
  });
  check('Renaming an inactive slot keeps both progression and checkpoints',()=>{
    const progress=copy(call('FDRL_StoreLoad','profile',false,maxSlot).payload);
    const run=copy(call('FDRL_StoreLoad','run',true,maxSlot).payload);
    assert(!call('FDRL_RenameProfile',maxSlot,'  '));
    assert(!call('FDRL_RenameProfile',maxSlot,'a'.repeat(49)));
    state.failedWrite='fd_profiles_v1.head.json';
    assert(!call('FDRL_RenameProfile',maxSlot,'Failed name'));
    state.failedWrite='';
    assert.equal(call('FDRL_StoreLoad','profiles').payload.entries[0].name,'Maxed test');
    assert(call('FDRL_RenameProfile',maxSlot,'  Test build  '));
    assert.equal(call('FDRL_StoreLoad','profiles').payload.entries[0].name,'Test build');
    assert.equal(state.slot,normalSlot);
    assert.deepEqual(copy(call('FDRL_StoreLoad','profile',false,maxSlot).payload),progress);
    assert.deepEqual(copy(call('FDRL_StoreLoad','run',true,maxSlot).payload),run);
    call('FDRL_SelectProfile',maxSlot);assert.equal(call('FDRL_ProfileSelectionName'),'Test build');
    call('FDRL_SelectProfile',normalSlot);
  });
  check('Creation reports write and activation failures with the right recovery',()=>{
    let nameError='';
    context.FDRL_ProfileNameError=message=>nameError=message;
    state.menus=['MainMenu','FD setup','Profiles','Name'];
    state.failedWrite='fd_profiles_v1.head.json';
    call('FDRL_CreateProfile',false,'Failed write',true);
    state.failedWrite='';
    assert.equal(nameError,'Could not save the profile list.');
    assert.equal(state.menus.at(-1),'Name');
    assert.equal(state.slot,normalSlot);
    assert.equal(call('FDRL_StoreLoad','profiles').payload.entries.length,2);

    state.applyFailure=true;
    call('FDRL_CreateProfile',false,'Saved profile',true);
    state.applyFailure=false;
    const saved=call('FDRL_StoreLoad','profiles').payload;
    assert.equal(saved.entries.length,3);
    assert.equal(saved.entries.find(entry=>entry.slot===saved.active).name,'Saved profile');
    assert.equal(state.shown,'FD setup');
    assert.match(state.dialogs.at(-1).message,/Your new profile was saved/);
    call('FDRL_SelectProfile',saved.active);
    assert(call('FDRL_ProfilesReady'));
    assert.equal(state.slot,saved.active);
    state.menus=['MainMenu'];
  });
  check('Existing progress is adopted in place with its old run intact',()=>{
    fs.readdirSync(disk).filter(n=>n.startsWith('fd_profiles_v1')).forEach(n=>fs.unlinkSync(path.join(disk,n)));
    const oldProfile=call('FDRL_EmptyProfile','old_owner');assert(call('FDRL_StoreSave','profile','old_owner',oldProfile,'legacy'));
    assert(call('FDRL_StoreSave','run','legacyrun',makeRun('legacyrun',3),'legacy'));
    const preserved=Object.fromEntries(fs.readdirSync(disk).filter(n=>n.startsWith('fd_profile_v1')||n.startsWith('fd_run_v1')).map(n=>[n,hash(fs.readFileSync(path.join(disk,n)))]));
    context.fdrlProfileSlots.ready=false;context.fdrlProfileSlots.error='';assert(call('FDRL_ProfilesInitialize'));assert.equal(state.slot,'legacy');assert.equal(context.fdrlProfileSlots.catalog.entries[0].name,'Profile 1');
    for(const [name,digest]of Object.entries(preserved))assert.equal(hash(fs.readFileSync(path.join(disk,name))),digest);
    assert.equal(call('FDRL_StoreLoad','run',true).payload.wave,3);
  });
  check('Menu return clears stale text and the launch-cancel button stays hidden',()=>{
    const s=source(solo);
    for(const n of ['FDSolo_MainMenuOpen','FDSolo_ReturnToMainMenuUI'])assert(fn(s,n).includes('soloUI.message = ""'));
    assert(fn(s,'FDSolo_Draw').includes('Hud_SetVisible( Hud_GetChild( soloUI.menu, "Back" ), false )'));
    assert(fn(s,'FDSolo_CheckResume').includes('!FDRL_ProfilesReady()'));
  });
  check('Scripts use public helpers for state owned by other files',()=>{
    assert(!/fdrl(?:LobbyProfile|StorageBusy|PilotCache|ProfileView|ProgressionUIReady)/.test(profiles));
    assert(!/fdrlProfileSlots/.test(profile+source(solo)));
    assert(fn(profile,'FDRL_ProfileCapture').includes('result.creation <- profile.creation'));
    assert(fn(profile,'FDRL_CommitLobbyEdits').includes('else if (!FDRL_ProfileIsMaxed(expect table(profile))) profile.customXP = {}'));
  });
  check('Drone success popups are removed while repair hints and failures remain',()=>{
    const mortar=source(`${mod}/fd_rl_mortar.nut`),server=source(`${mod}/fd_rl_server.nut`),client=source(`${mod}/fd_rl_client.nut`);
    assert(!mortar.includes('Mortar Hunter Drones repaired:'));
    assert(!server.includes('Mortar Hunter squad: four drones.'));
    assert(client.includes('Press %use% to repair Mortar Hunter Drones'));
    assert(mortar.includes('FDRL_MortarRestoreFull(player,squad'));
    assert(server.includes('Coins returned; try again outside.'));
  });
  check('Live save files were not changed by mock checks',()=>assert.deepEqual(saveHashes(),before));
  // Keep a simple browser mock of the actual labels and profile states.
  const mock='<!doctype html><meta charset="utf-8"><title>FD Profiles menu mock</title><style>body{background:#14222d;color:#eee;font:18px Arial;padding:40px;max-width:760px}button{display:block;background:#24445a;color:white;border:1px solid #809bac;padding:12px;margin:9px 0;width:320px;text-align:left}small{color:#aebfca}</style><h1>FRONTIER DEFENSE EXPANDED</h1><small>Simple layout mock; native game fonts and layout need player checking.</small><section id="view"></section><script>const v=document.getElementById("view"),names=["Profile 1","Profile 2"];let p=names[0];function button(text,fn){let b=document.createElement("button");b.textContent=text;b.onclick=fn;v.append(b)}function setup(){v.innerHTML="<p>"+p+"</p>";button("Start New Run",()=>{});if(p==="Profile 1")button("Resume Previous Run",()=>{});button("Select Map",()=>{});button("Difficulty",()=>{});button("Profiles",profiles)}function profiles(){v.innerHTML="<h2>PROFILES</h2><p>Choose a profile to load its progress and saved run.</p>";for(const n of names){button(n+(n===p?" (Current)":""),()=>{p=n;setup()})}button("Create Profile",create);button("Back",setup)}function create(){v.innerHTML="<h2>CREATE PROFILE</h2><p>Each profile has its own progress and saved run.</p>";for(const n of ["Normal Progression","Fully Maxed"]){button(n,()=>{p="Profile "+(names.length+1);names.push(p);setup()})}button("Cancel",profiles)}setup()</script>';
  fs.writeFileSync(path.join(reportDir,'menu-mock.html'),mock);
  fs.writeFileSync(path.join(reportDir,'result.json'),JSON.stringify({passed:true,checks,limits:'Adapted-source disk/UI mock only. No native compilation, gameplay, controller, save/resume match, or LAN checks.',sourceHashes:Object.fromEntries(files.map(n=>[n,hash(fs.readFileSync(path.join(temp,n)))]))},null,2));
  console.log(`PASS ${checks.length} profile disk/UI mock checks. Evidence: ${reportDir}`);
} catch(error) {
  fs.mkdirSync(reportDir,{recursive:true});fs.writeFileSync(path.join(reportDir,'result.json'),JSON.stringify({passed:false,checks,error:String(error.stack)},null,2));
  console.error(error.stack);process.exitCode=1;
} finally {
  const relative=path.relative(testing,temp);
  if(!relative || relative.startsWith('..') || path.isAbsolute(relative))throw Error('Unsafe temporary cleanup path');
  fs.rmSync(temp,{recursive:true,force:true});
}
