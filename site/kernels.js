'use strict';
const one=s=>document.querySelector(s), all=s=>[...document.querySelectorAll(s)];
const make=(tag,text,cls)=>{
  const e=document.createElement(tag);e.textContent=text;
  if(cls)e.className=cls;
  return e;
};
const link=(text,url)=>{
  const a=make('a',text);a.href=url;return a;
};
const chapters=all('.reading>article'), nav=all('.toc a');
const compared=[];
let timer;
function message(s){
  one('#toast').textContent=s;
  clearTimeout(timer);
  timer=setTimeout(()=>{one('#toast').textContent=''},2600);
}
function position(){
  const current=chapters.filter(c=>c.getBoundingClientRect().top<=innerHeight*.32).pop()||chapters[0];
  nav.forEach(a=>{
    a.classList.toggle('active',a.hash==='#'+current.id);
    if(a.classList.contains('active'))a.setAttribute('aria-current','location');
    else a.removeAttribute('aria-current');
  });
}
addEventListener('scroll',position,{passive:true});position();
for(const entry of guide.rows){
  const row=make('tr','');
  row.append(make('th',entry.name),make('td',entry.a.join(', ')),make('td',entry.b.join(', ')));
  one('#lineLookup').append(row);
}
all('.command').forEach(block=>{
  const b=make('button','');b.setAttribute('aria-label','Copy commands');b.title='Copy commands';
  b.innerHTML='<svg viewBox="0 0 24 24"><rect x="8" y="8" width="13" height="13" rx="2"/><path d="M15 5V3H3v12h2"/></svg>';
  b.onclick=async()=>{
    try{await navigator.clipboard.writeText(block.querySelector('code').textContent);message('Copied')}
    catch{
      const range=document.createRange();range.selectNodeContents(block.querySelector('code'));
      const s=window.getSelection();s.removeAllRanges();s.addRange(range);
      message('Commands selected. Use your keyboard to copy.');
    }
  };
  block.append(b);
});
for(const r of guide.records){
  const item=make('div','');
  item.append(link(r.name,r.local));
  if(r.url)item.append(' · ',link('MIT ↗',r.url));
  item.append(make('code',r.sha));
  one('#digests').append(item);
}
const picker=one('.picker'), field=one('#inputs'), status=one('#matchStatus');
const saveResults=one('#saveResults');
saveResults.onclick=()=>{
  const text=[
    'Zeta Audit · File comparisons · '+new Date().toISOString(),
    'Compared against digests packaged with this site. No proof was run.',
    ...compared.map(e=>JSON.stringify(e))
  ].join('\n');
  const a=link('Download',URL.createObjectURL(new Blob([text+'\n'],{type:'text/plain;charset=utf-8'})));
  a.download='zeta-audit-comparisons.txt';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),3000);
};
function clearFiles(){
  compared.length=0;one('#results').replaceChildren();field.value='';
  saveResults.hidden=one('#empty').hidden=true;status.textContent='Comparisons cleared.';
}
one('#empty').onclick=clearFiles;
async function compare(files){
  if(field.disabled||files.length===0)return;
  if(!globalThis.crypto?.subtle){
    status.textContent='SHA-256 is unavailable in this browser context. Use the command below.';
    return;
  }
  field.disabled=true;saveResults.hidden=one('#empty').hidden=true;
  const inputs=Array.from(files);
  for(const file of inputs){
    let sha='',match=null,result='';
    const named=guide.records.find(r=>r.name===file.name||r.local.split('/').pop()===file.name);
    status.textContent='Checking '+file.name+'…';
    try{
      if(file.size>4194304){result='Skipped · larger than 4 MiB'}
      else{
        const bytes=await crypto.subtle.digest('SHA-256',await file.arrayBuffer());
        sha=Array.from(new Uint8Array(bytes),b=>b.toString(16).padStart(2,'0')).join('');
        match=guide.records.find(r=>r.sha===sha);
        if(named && named.sha!==sha)result='Mismatch · different bytes for this filename';
        else if(match)result='Match · '+match.name;
        else result='No matching digest in the kit';
      }
    }catch{result='Could not read this file.'}
    const ok=!!match && (!named||named===match);
    compared.push({file:file.name,size:file.size,sha256:sha,result});
    const li=make('li','',ok?'same':'different');
    li.append(make('span',file.name),make('strong',result));
    if(sha)li.append(make('code',sha));
    if(named&&!ok&&sha)li.append(make('code','Expected '+named.sha));
    one('#results').append(li);
  }
  status.textContent='Files compared or skipped this visit · '+compared.length+'. No proof was run.';
  field.value='';field.disabled=false;saveResults.hidden=one('#empty').hidden=false;
}
field.addEventListener('change',()=>compare(field.files));
picker.addEventListener('dragover',e=>{e.preventDefault();picker.classList.add('over')});
picker.addEventListener('dragleave',()=>picker.classList.remove('over'));
picker.addEventListener('drop',e=>{e.preventDefault();picker.classList.remove('over');compare(e.dataTransfer.files)});

// Both examples are readable without scripting and in the printed guide.
const choices=all('#reflectCases button');
function chooseSentence(selected){
  for(const button of choices){
    const active=button===selected;
    button.setAttribute('aria-pressed',String(active));
    document.getElementById(button.getAttribute('aria-controls')).hidden=!active;
  }
}
for(const button of choices)button.onclick=()=>chooseSentence(button);
chooseSentence(choices[0]);
one('#reflectCases').hidden=false;
