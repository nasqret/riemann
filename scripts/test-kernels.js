// Run this expression on kernels.html in a fresh tab. It exercises only the page.
(async()=>{
const check=(x,msg)=>{if(!x)throw new Error(msg)};
const q=s=>document.querySelector(s),all=s=>[...document.querySelectorAll(s)];
check(all('#lineLookup tr').length===6,'six configurations');
check(q('header .auditNav').getAttribute('href')==='index.html','RH home link');
const entries=all('#status tbody th a');
check(entries.length===6,'status for every configuration');
for(const e of entries){
  check(q(e.hash).nextElementSibling.textContent.includes('Remaining gap.'),'limits for '+e.textContent);
  check(all('#lineLookup th').some(h=>h.textContent===e.textContent),'missing receipt '+e.textContent);
}
check(all('#digests code').length===13,'13 published and local fingerprints');
const sections=all('.reading>article');
check(sections.length===9,'nine chapters');
check(all('.toc a').map(a=>a.hash).join()===sections.map(a=>'#'+a.id).join(),'chapter navigation order');
check(sections.at(-1).id==='self-verification','final chapter');
const choices=all('#reflectCases button');
check(choices.length===2&&!q('#reflectCases').hidden,'both reflection cases available');
for(const i of [0,1,0]){
  choices[i].click();
  for(const button of choices){
    const panel=q('#'+button.getAttribute('aria-controls'));
    check(panel.hidden===(button!==choices[i]),'reflection panel visibility');
    check(button.getAttribute('aria-pressed')===String(!panel.hidden),'reflection button state');
  }
  check(q('.instances>div:not([hidden])').id===(i?'reflectFalse':'reflectRH'),'selected sentence');
  await document.fonts.ready;
  check(document.documentElement.scrollWidth===innerWidth,'overflow in reflection example');
}
check(!q('input[type="checkbox"],progress,#notes'),'no reading tracker');
sections.forEach((c,i)=>check(c.querySelector('.sectionNav a').hash==='#'+(sections[i+1]?.id||'top'),'section jump'));
for(const a of all('a[href^="#"]'))check(q(a.hash),'missing anchor '+a.hash);
const dt=new DataTransfer();
dt.items.add(new File(['changed log'],'mit-compact.log'));
dt.items.add(new File([new Uint8Array(4194305)],'oversize.txt'));
q('.picker').dispatchEvent(new DragEvent('drop',{dataTransfer:dt,bubbles:true,cancelable:true}));
for(let i=0;i<100&&q('#inputs').disabled;i++)await new Promise(r=>setTimeout(r,20));
check(q('#results').textContent.includes('Mismatch'),'bad file failed closed');
check(q('#results').textContent.includes('Skipped'),'oversize blocked');
check(!q('#saveResults').hidden,'export comparisons available');
q('#empty').click();
check(q('#saveResults').hidden,'export hidden after clearing');
check(q('#results').childElementCount===0,'clear records');
all('details').forEach(d=>d.open=true);
await document.fonts.ready;
check(document.documentElement.scrollWidth===innerWidth,'overflow '+document.documentElement.scrollWidth);
check(!performance.getEntriesByType('resource').some(r=>r.name.startsWith("http")&&!r.name.startsWith(location.origin)),'unexpected network request');
return {width:innerWidth,rows:all('#lineLookup tr').length,sections:sections.length,commands:all('.command button').length};
})()
