// Executes production menu functions through a small Squirrel-to-JS adapter.
// This checks menu state and data flow, not native compilation or gameplay.
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname, '../..');
const base = 'R2Roguelike/mods/Roguelike.UI/mod/scripts/vscripts/ui/';
const temp = path.join(root, '.fd-preparation/testing', `r2-loadouts-${Date.now()}`);
const results = path.join(root, '.fd-preparation/test-results/r2roguelike-loadouts-2026-11-01');
const checks = [];
function extract(source, name) {
  const start = source.search(new RegExp('(?:bool|void) function ' + name + '\\('));
  assert(start >= 0, `Missing production function ${name}`);
  const open = source.indexOf('{', start);
  let depth = 1, end = open;
  while (depth && ++end < source.length) {
    if (source[end] === '{') depth++;
    if (source[end] === '}') depth--;
  }
  assert.equal(depth, 0);
  return source.slice(start, end + 1)
    .replace(/\/\/[^\n]*/g, '')
    .replace(/\b(?:bool|void) function /g, 'function ')
    .replace(/foreach \(RoguelikeLoadout (\w+) in ([^)]+)\)/g, 'for (const $1 of $2)')
    .replace(/function\s+\w+\([^)]*\)/g, header => header.replace(/\b(?:var|int|RoguelikeLoadout)\s+/g, ''))
    .replace(/\b(?:array<string>|table|var|int|bool) (?=\w)/g, 'let ')
    .replace(/\.len\(\)/g, '.length')
    .replace(/\.clear\(\)/g, '.splice(0)')
    .replace(/\.contains\(/g, '.includes(')
    .replace(/\.append\(/g, '.push(')
    .replace(/<-/g, '=');
}
function check(label, run) { run(); checks.push(label); }
try {
  fs.mkdirSync(temp, {recursive:true});
  for (const name of ['menu_run_setup.nut', 'menu_limited_loadout_choice.nut'])
    fs.copyFileSync(path.join(root, base, name), path.join(temp, name));
  const setup = fs.readFileSync(path.join(temp, 'menu_run_setup.nut'), 'utf8');
  const choices = fs.readFileSync(path.join(temp, 'menu_limited_loadout_choice.nut'), 'utf8');
  const state = {loadouts:['kit0'], runData:{}, convars:{}, closed:0, pool:0, ui:{}};
  const context = vm.createContext({
    file:{menu:'menu', selectedLoadouts:[], choices:[], choice:-1, option1:-1, option2:-1},
    VALID_LOADOUTS:[], eVGUIButtonState:{None:0, Disabled:3},
    eVGUIButtonLoadoutState:{None:0, Selected:1},
    Roguelike_GetTitanLoadouts:()=>state.loadouts.slice(),
    Roguelike_GetRunData:()=>state.runData,
    SetConVarString:(key, value)=>{state.convars[key]=value; state.loadouts=value.split(' ');},
    GetConVarString:key=>state.convars[key],
    JoinStringArray:(values, separator)=>values.join(separator),
    GetAllModsForLootPool:(isTitan, slot)=>{assert.equal(isTitan,true); assert.equal(slot,4); state.pool++; return ['new-pool'];},
    CloseActiveMenu:()=>state.closed++, Hud_GetChild:(_menu, name)=>name,
    Hud_SetVisible:(name, value)=>{state.ui[name+'Visible']=value;},
    VGUIButton_SetState:(name, value)=>{state.ui[name+'State']=value;},
    VGUIButtonLoadout_SetState:(name, value)=>{state.ui[name+'CardState']=value;},
    VGUIButtonLoadout_SetText:(name, value)=>{state.ui[name+'Text']=value;},
    VGUIButtonLoadout_SetDescriptionText:()=>{}, FormatDescription:text=>text,
    GetConVarInt:()=>{throw Error('Unexpected progression/reroll check');},
    GetConVarBool:()=>{throw Error('Unexpected broad cheat check');},
    PRandomInt:()=>{throw Error('Unexpected random choice');}
  });
  for (const name of ['OnMenuOpen','BrowseChoices','PreviousChoicesClick','NextChoicesClick',
    'Choice1Click','Choice2Click','ConfirmClick','UpdateLoadoutButtons'])
    vm.runInContext(extract(choices, name), context);
  vm.runInContext(extract(setup, 'Roguelike_IsLoadoutUnlocked'), context);
  const catalog = n=>Array.from({length:n}, (_,i)=>({name:'Titan '+i, primary:'kit'+i, description:'description'}));
  check('Every registered kit is unlocked without changing global cheat state', ()=>{
    for (const bit of [-1,0,1,2,3,4,5,6,7,30])
      assert.equal(context.Roguelike_IsLoadoutUnlocked({unlockBit:bit}),true);
    assert.deepEqual(state.convars,{});
  });
  check('Both card positions reach every alternative for every starting kit', ()=>{
    for (const total of [8,9]) for(let primary=0; primary<total; primary++) {
      context.VALID_LOADOUTS=catalog(total); state.loadouts=['kit'+primary];
      context.OnMenuOpen(); const seen=new Set();
      for(let page=0; page<total*2; page++) {
        for (const index of [context.file.option1,context.file.option2]) {
          const key=context.file.choices[index].primary;
          assert.notEqual(key,state.loadouts[0]); seen.add(key);
        }
        const before=context.file.option1;
        context.NextChoicesClick(null); context.PreviousChoicesClick(null);
        assert.equal(context.file.option1,before);
        context.NextChoicesClick(null);
      }
      assert.equal(seen.size,total-1);
    }
  });
  check('Zero, one and two alternatives are safe; reopening restores browse controls', ()=>{
    for(let total=1; total<=9; total++) {
      context.VALID_LOADOUTS=catalog(total); state.loadouts=['kit0']; context.OnMenuOpen();
      assert.equal(state.ui.Choice1Visible,total>1);
      assert.equal(state.ui.Choice2Visible,total>2);
      assert.equal(state.ui.RerollChoice1State,total>3?0:3);
      for(let i=0;i<20;i++) {context.PreviousChoicesClick(null);context.NextChoicesClick(null);}
      assert.equal(context.file.choice,-1);
    }
  });
  check('Confirmation stores the selected pair and refreshes its chip pool exactly once', ()=>{
    for(const slot of [1,2]) {
      context.VALID_LOADOUTS=catalog(9); state.loadouts=['kit0']; state.runData={};
      context.OnMenuOpen(); const initialPool=state.pool;
      context.ConfirmClick(null); assert.equal(state.pool,initialPool);
      context.NextChoicesClick(null);
      context['Choice'+slot+'Click'](null);
      const selected=context.file.choices[context.file.choice].primary;
      context.ConfirmClick(null);
      assert.deepEqual(state.loadouts,['kit0',selected]);
      assert.equal(state.runData.loadouts,state.loadouts.join(' '));
      assert.deepEqual(state.runData.lockedTitanMods4,['new-pool']);
      context.ConfirmClick(null); assert.equal(state.pool,initialPool+1);
      context.OnMenuOpen(); context.Choice1Click(null); context.ConfirmClick(null);
      assert.equal(state.loadouts.length,2); assert.equal(state.pool,initialPool+1);
    }
  });
  check('Browsing clears stale selection; external changes cannot create duplicate kits', ()=>{
    context.VALID_LOADOUTS=catalog(9); state.loadouts=['kit0']; context.OnMenuOpen();
    context.Choice1Click(null); context.NextChoicesClick(null);
    assert.equal(context.file.choice,-1);
    context.Choice2Click(null); state.loadouts=[context.file.choices[context.file.choice].primary];
    const before=state.pool; context.ConfirmClick(null); assert.equal(state.pool,before);
    context.file.choice=999; context.ConfirmClick(null); assert.equal(state.pool,before);
  });
  check('Menu callbacks exist; no reroll counters or random selection remain', ()=>{
    for(const callback of choices.matchAll(/VGUIButton(?:Loadout)?_OnClick\([^\n]+, (\w+) \)/g))
      assert(choices.includes('void function '+callback[1]+'('));
    assert(!/PRandom|rerollsLeft|rerollCount|REROLL_COUNT/.test(choices));
    assert(choices.includes('"PREVIOUS"') && choices.includes('"NEXT"'));
  });
  fs.mkdirSync(results,{recursive:true});
  fs.writeFileSync(path.join(results,'menu-mock.json'),JSON.stringify({passed:true,
    limitation:'Production functions adapted to JavaScript; no native compilation or player input test.',checks},null,2)+'\n');
  console.log(`PASS: ${checks.length} checks. Report: ${path.relative(root,results)}/menu-mock.json`);
} catch (error) {
  console.error('FAIL:',error.stack); process.exitCode=1;
} finally {
  const resolved=path.resolve(temp), allowed=path.resolve(root,'.fd-preparation/testing')+path.sep;
  assert(resolved.startsWith(allowed));
  fs.rmSync(resolved,{recursive:true,force:true});
}
