(async()=>{
const errors=[];const record=e=>errors.push(e.message);addEventListener('error',record);
const check=(x,msg)=>{if(!x)throw new Error(msg)};
const q=s=>document.querySelector(s),list=s=>Array.from(document.querySelectorAll(s));
check(list('.math').length===list('.katex').length,'math');
check(list('#verdicts summary').length===6,'verdicts');
check(q('header .auditNav').getAttribute('href')==='kernels.html','kernel guide link');
check(q('#kernels a[href="kernels.html#self-verification"]'),'final chapter link');
check(q('a.trustGuide').getAttribute('href')==='kernels.html#status','status table link');
for(const row of list('#verdicts details')){
  const id=row.querySelector('summary span').textContent.toLowerCase().replace(' ','-');
  check(row.querySelector('a[href^="kernels.html"]').hash==='#'+id,'checker link '+id);
}
check(!list('a[href^="#"]').filter(a=>!q(a.hash)).length,'anchors');
check(!performance.getEntriesByType('resource').some(r=>r.name.startsWith("http")&&!r.name.startsWith(location.origin)),'network');
const vague=new Set();
for(const tab of list('.tabs button')){
  tab.click();const filename=q('#filename').getAttribute('href');
  check(q('#download').getAttribute('href')===filename,'download');
  if(!q('#whole').hidden)q('#whole').click();
  const shown=list('.line').map(l=>l.textContent.trimEnd()).join('\n');
  const expected=audit.sources[filename].trimEnd().split('\n').slice(+q('.line').dataset.n-1,+list('.line').at(-1).dataset.n).join('\n');
  check(shown===expected,'excerpt '+filename);
  for(const t of list('.tok'))if(t.dataset.tip.startsWith('A name')||t.dataset.tip.startsWith('A local variable.')||t.dataset.tip.startsWith('A local proof'))vague.add(t.textContent);
}
q('[data-view="claim"]').click();
const first=q('.tok');
first.click();check(!q('#tooltip').hidden,'tooltip tap');
first.focus();first.dispatchEvent(new KeyboardEvent('keydown',{key:'ArrowRight',bubbles:true}));
check(q('#tooltip').textContent.includes('proposition'),'arrow key');
document.dispatchEvent(new KeyboardEvent('keydown',{key:'Escape',bubbles:true}));
check(q('#tooltip').hidden,'escape');
q('#terms').value=400;q('#terms').dispatchEvent(new Event('input'));
check(q('#result').textContent==='1.644834','sum squares');
q('#sample [data-s="1"]').click();check(q('#result').textContent==='9.787606','harmonic');
q('#sample [data-s="0"]').click();check(q('#result').textContent==='10,000','zero');
for(const s of [-2,-1,0,2]){
  q('#examples [data-s="'+s+'"]').click();
  check(list('#triangle div').length===5,'rows');
}
check(list('#triangle div span:first-child').map(x=>x.textContent).join()==='1,1/2,1/3,1/4,1/5','differences');
for(const d of list('details'))d.open=true;
check(document.documentElement.scrollWidth===innerWidth,'overflow '+document.documentElement.scrollWidth);
await document.fonts.ready;
q('.reset').click();
await new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r)));
const canvas=q('#surface'), before=canvas.toDataURL();
canvas.dispatchEvent(new KeyboardEvent('keydown',{key:'ArrowRight'}));
await new Promise(r=>requestAnimationFrame(r));check(before!==canvas.toDataURL(),'rotation');
q('.reset').click();await new Promise(r=>requestAnimationFrame(r));check(before===canvas.toDataURL(),'reset');
removeEventListener('error',record);check(!errors.length,errors.join(' '));
check(vague.size===0,'missing token descriptions '+[...vague].join(' '));
return {width:innerWidth,math:list('.katex').length,codeViews:list('.tabs button').length,details:list('details').length,vague:[...vague]};
})()
