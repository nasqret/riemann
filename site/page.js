'use strict';
const $ = s=>document.querySelector(s), $$ = s=>Array.from(document.querySelectorAll(s));
const el = (tag, text, cls)=>{
  const e = document.createElement(tag); e.textContent=text;
  if(cls) e.className=cls;
  return e;
};
// A ZIP cannot contain a copy of itself. In an offline folder offer the
// proof directly. The local HTTP version offers the rebuilt, complete kit.
if(location.protocol==='file:'){
  $('#bundle').href='evidence/compact/grh-compact.tar.gz';
  $('#bundle').lastChild.textContent='Download compact proof';
}
function math(e) {
  katex.render(e.textContent.trim(),e,{displayMode:e.classList.contains('display'),throwOnError:true,trust:false});
}
$$('.math').forEach(math);
function switches(id, choose) {
  const panel = $(id);
  panel.addEventListener('click',e=>{
    const button=e.target.closest('button');
    if(!button) return;
    panel.querySelectorAll('button').forEach(b=>b.setAttribute('aria-pressed',String(b===button)));
    choose(+button.dataset.s);
  });
}
let exponent=2;
function sum(){
  const n=Math.round(10**(+$('#terms').value/100));
  let value=0;
  for(let m=n;m>=1;m--)value+=1/m**exponent;
  $('#terms').setAttribute('aria-valuetext',n+(n===1?' term':' terms'));
  $('#count').textContent=n.toLocaleString('en-US')+(n===1?' term':' terms');
  $('#result').textContent=exponent===0?n.toLocaleString('en-US'):value.toFixed(6);
  $('#limit').textContent=exponent===2?'π²/6 ≈ 1.644934':'Diverges';
  $('#behavior').textContent=[
    'Every term equals 1. The sum grows by 1 at each step.',
    'Each block from 2ᵏ + 1 through 2ᵏ⁺¹ adds at least ½. There are infinitely many such blocks.',
    'Even all the remaining terms together add less than 1/'+n+', by comparison with the integral of 1/x².'
  ][exponent];
}
$('#terms').oninput=sum;
switches('#sample',s=>{exponent=s;sum()});sum();
function differences(s) {
  let row=Array.from({length:5},(_,k)=>(k+1)**(1-s));
  const box=$('#triangle');box.replaceChildren();
  for(let i=0;i<5;i++){
    const r=el('div','');
    row.forEach((value,k)=>{
      let label=String(value).replace('-','−');
      if(s===2 && !(k===0&&i===0))label='1/'+Math.round(1/value);
      r.append(el('span',label));
    });
    box.append(r);
    row=row.slice(1).map((v,k)=>row[k]-v);
  }
  $('#work').textContent={
    0:'The highlighted entries give (1 − 1/2) ÷ (−1) = −1/2. Every later row is zero.',
    '-1':'The highlighted entries give (1 − 3/2 + 2/3) ÷ (−2) = −1/12. Every later row is zero.',
    '-2':'The highlighted entries give (1 − 7/2 + 12/3 − 6/4) ÷ (−3) = 0. This is a trivial zero.',
    2:'The highlighted entries continue as 1, 1/2, 1/3, … . The row weights turn them into reciprocal squares.'
  }[s];
}
switches('#examples',differences);differences(0);

const nav=$$('.toc a');
function track(){
  const pos = nav.filter(a=>$(a.hash).getBoundingClientRect().top<=innerHeight*.35).pop() || nav[0];
  nav.forEach(a=>a.classList.toggle('active',a===pos));
}
addEventListener('scroll',track,{passive:true});track();

for(const [name,numbers,line] of audit.checks){
  const item=el('details',''), title=el('summary','');
  title.append(el('span',name),el('span',(numbers.length>1?'Lines ':'Line ')+numbers.join(', '),'ln'),el('span','Accepted','accept'));
  const detail=el('div','');
  detail.append(el('code',line),el('p','See '+(numbers.length>1?'lines ':'line ')+numbers.join(' and ')+' of the saved log.'+(numbers.length>1?' This checker runs twice in the same comparison.':'')));
  const link=el('a','Open the saved log ↗');
  link.href='evidence/mit-compact.log';detail.append(link);
  const explain=el('a','What remains unverified? ↗');
  explain.href='kernels.html#'+name.toLowerCase().replace(' ','-');
  detail.append(' · ',explain);
  item.append(title,detail);$('#verdicts').append(item);
}

let timer;
function message(s){
  $('#toast').textContent=s;clearTimeout(timer);
  timer=setTimeout(()=>{$('#toast').textContent=''},2600);
}
async function copyText(s){
  try{await navigator.clipboard.writeText(s);message('Copied');}
  catch{
    const area=el('textarea',s);area.style.position='fixed';area.style.top='0';document.body.append(area);
    area.select();const ok=document.execCommand('copy');area.remove();message(ok?'Copied':'Select the text and copy it manually.');
  }
}
$$('.command').forEach(block=>{
  const button=el('button','');button.setAttribute('aria-label','Copy commands');button.title='Copy commands';
  button.innerHTML='<svg><use href="#copy"/></svg>';
  button.onclick=()=>copyText(block.querySelector('code').textContent);
  block.append(button);
});

// Authored glossary. These are reading aids, not responses from a live Lean server.
const tips={
'def':'Introduce a definition. This supplies a meaning for a name, without proving that the statement is true.',
'RiemannHypothesis':'The proposition that every zero under the three stated conditions has real part ½.',
'Prop':'Lean’s type of propositions. A term of a proposition is a proof of it.',
':':'Read “has type”. For instance, s : ℂ means that s is a complex number.',
':=':'Read “is defined as”. For a theorem the expression on the right is its proof.',
'∀':'For every. One counterexample would refute a universal claim.',
'∃':'There exists at least one choice making the following condition true.',
'¬':'Negation. Here ¬∃ means that no natural number gives this value of s.',
's':'The complex input x + iy. Its horizontal coordinate is x.',
'ℂ':'Complex numbers. Each has a real part and an imaginary part.',
'ℕ':'Natural numbers starting with zero. Here n = 0, 1, 2, … gives −2, −4, −6, … in the exclusion.',
'ℂₕ':'Complex numbers built in the independent Hasse file.',
'ℝ':'Real numbers. The final division by two happens here.',
'ℚ':'Rational numbers, represented exactly as fractions.',
'=':'Equality of the expressions on the two sides. A zero is an input where the value equals 0.',
'≠':'Is different from. The pole at 1 must be excluded explicitly.',
'→':'Implication between propositions. In a type, A → B denotes functions from A to B.',
'↔':'If and only if. Both directions must hold.',
'∧':'Both the condition on the left and the condition on the right must hold.',
'riemannZeta':'The function ζ. The standalone file uses Hasse’s series. Mathlib gives its own construction.',
'riemannHypothesis':'The proof imported from the compact project’s Main module. Its type is Mathlib’s RiemannHypothesis.',
'0':'Zero in the type determined by the expression. ζ(s) = 0 means that s is a zero.',
'1':'One. It marks the excluded pole and supplies the numerator of ½ in the conclusion.',
'2':'Two. Multiplication by −2 generates the excluded negative even integers. Division by 2 gives the critical line.',
'n':'A natural number index. Counting starts at zero.',
'k':'A position in a row of finite differences, starting at zero.',
'j':'An index used to enumerate terms of a series or sequence.',
'i':'A natural number index.',
'*':'Multiplication. In −2 * (n + 1), n is converted to a complex number.',
'+':'Addition. Adding one shifts a zero-based index to start at one.',
'-':'Subtraction, or negation in front of one number. In −2 the minus sign negates 2.',
'/':'Division. In the conclusion 1 / 2 is the real number one half.',
'^':'Raise the base to the exponent. The positive integer base uses the real logarithm for complex powers.',
're':'The real coordinate of a complex number. For x + iy, this is x.',
'im':'The imaginary coordinate of a complex number. For x + iy, this is y.',
'.':'Field or method notation. For example s.re selects the real coordinate of s.',
',':'Ends a list of bound variables, or separates entries in a pattern or list.',
'(':'Start a group. Parentheses also enclose an argument and its type.',
')':'End the group or typed argument.',
'{':'Begin an implicit argument, a subtype, or a set such as the singleton {1}.',
'}':'End the implicit argument, subtype or set.',
'ᶜ':'Set complement. {1}ᶜ is the whole plane with 1 removed.',
'[':'Start a list of rewrite rules, or an instance argument inferred by Lean.',
']':'End this list or inferred argument.',
'fun':'An anonymous function. Read fun n => … as “send n to …”.',
'=>':'Separates the input pattern of a function from its output.',
'if':'Choose a value by cases. A total Lean function must return a value for every input.',
'then':'The result when the condition is true.',
'else':'The result when the condition is false.',
'let':'Give an expression a local name for the rest of the definition or proof.',
'f':'A function. In Hasse’s formula its value at k is (k+1) raised to 1−s.',
'g':'A second function, for comparison with f.',
'exp':'Complex exponential, defined here by the sum of zⁿ/n!.',
'logSucc':'The natural logarithm of k+1, expressed using a rational series.',
'difference':'Apply the rule f(k) − f(k+1) repeatedly. The last argument gives the starting position.',
'series':'Take partial sums and pass to the limit of each complex coordinate.',
'ofNat':'Embed a natural number as a complex number with imaginary part zero.',
'Continues':'A function is complex differentiable away from 1 and actually sums the Dirichlet series when Re(s) > 1.',
'DifferentiableOn':'Complex differentiability at all points of the given open set. This implies analyticity there.',
'HasSum':'Convergence to the specified sum. This excludes a fallback value for a divergent series.',
'Set.EqOn':'The functions agree at every point of the indicated set. No equality is asserted at the missing point.',
'continuation':'There exists a function satisfying Continues. All such functions agree with it off 1.',
'existsZeta':'Proof that Mathlib’s ζ has the required analytic and series properties.',
'unique':'Use the identity theorem to identify a continuation with Mathlib’s ζ on the punctured plane.',
'onLine':'The RH conclusion for an arbitrary analytic continuation of the original series.',
'theorem':'Declare a proposition together with a proof that Lean is asked to check.',
'by':'Begin the proof as a sequence of tactic steps.',
'intro':'Introduce the next variable or assumption into the proof.',
'hf':'A hypothesis about f. In FromSeries it supplies analyticity and the series sum.',
'hg':'The corresponding assumption for g.',
'hz':'A hypothesis about a value or its sum. In onLine it says that f(s) is zero.',
'hn':'In onLine, the assumption excluding −2, −4, −6, … .',
'hp':'The point differs from 1, so equality of the continuations applies there.',
'equal':'The value of f at s equals the value of Mathlib’s ζ there.',
'symm':'Reverse an equality, interchanging its two sides.',
'trans':'Combine a = b and b = c into a = c.',
'have':'Prove or name an intermediate fact.',
'exact':'Supply a proof term whose type matches the current goal.',
'Set.mem_compl_singleton_iff':'Membership outside a one-point set means inequality with that point.',
'mpr':'Use an equivalence from right to left.',
'mp':'Use an equivalence from left to right.',
'⟨':'Construct a pair, package several facts, or give a witness and a proof.',
'⟩':'Finish the construction.',
'_':'An unnamed argument or an expression inferred by Lean.',
'<':'Strict inequality. The right half-plane consists of points with 1 < s.re.',
'≤':'Less than or equal to.',
'LogSeries':'First input. The rational logarithm sums at k/(k+1) converge to log(k+1).',
'ExpSeries':'Second input. The exponential Taylor sums converge to the reference complex exponential.',
'HasseSeries':'Third input. The row sums converge and, after division by s−1, give the reference ζ off 1.',
'hl':'Proof of the logarithm series identity, taken as an argument.',
'he':'Proof of the exponential series identity, or a locally named intermediate equality.',
'hs':'A hypothesis. In the comparison theorem this supplies the Hasse series identity.',
'equivalent':'Conditional equivalence. The three arguments before the colon are required inputs.',
'Hasse':'Namespace containing the independent number system and series definition.',
'transfer':'Use preservation of zeros and of the conditions on s to transfer RH in both directions.',
'zeta_eq':'Agreement of the zeta functions away from 1, given all three series inputs.',
'equal_iff':'The conversion between number systems preserves and reflects equality.',
'complex_zero':'The map between complex numbers sends zero to zero.',
'apply':'Use a theorem to reduce the goal to its hypotheses.',
'rw':'Rewrite a goal or hypothesis with the listed equalities.',
'←':'Apply this equality in the reverse direction.',
'h1':'A proof that s is outside the pole.',
'import':'Make declarations from another Lean module available in this file.',
'Main':'The compact proof project’s entry module. This brings in the proof of RH.',
'Mathlib':'The Lean mathematics library, including the complex analysis used in this argument.',
'namespace':'Group names under a common prefix. This helps avoid name clashes.',
'private':'Keep this helper internal to the current file.',
'removeZero':'Drop the zero term in Mathlib’s L-series convention and start at the positive integer 1.',
'LSeriesHasSum':'The indexed L-series has this sum, with the term at zero defined to be zero.',
'LSeriesHasSum_one':'Mathlib theorem relating the constant-one L-series and ζ for real part greater than one.',
'analyticOn_riemannZeta':'Mathlib proves that ζ is analytic on a neighborhood of each point other than 1.',
'differentiableOn_riemannZeta':'Mathlib’s theorem giving the complex derivative away from 1.',
'eqOn_of_preconnected_of_eventuallyEq':'Identity theorem. Agreement near one point gives equality everywhere in a connected analytic domain.',
'IsPreconnected':'The set cannot be split into two disjoint nonempty relatively open pieces.',
'IsOpen':'Every point of this region is surrounded by a disk inside the region.',
'point':'The point 2 belongs to the plane with the pole removed.',
'region':'The open half-plane with real part greater than one.',
'inside':'The point 2 lies in that open half-plane.',
'connected':'Removing 1 leaves the plane connected.',
'filter_upwards':'Use the stated neighborhood conditions at all sufficiently close points.',
'refine':'Build a proof with blanks and leave each blank as a new goal.',
'simpa':'Simplify the goal and a supplied fact until they match.',
'simp':'Simplify using the listed facts and standard simplification rules.',
'norm_num':'Prove a numerical equality or inequality by normalization.',
'end':'Close the current namespace or section.',
'#print':'Ask Lean to print information about a declaration.',
'axioms':'List foundational assumptions used by a declaration. Explicit hypotheses appear in its type instead.',
'#check':'Ask Lean to display the type of an expression.',
'noncomputable':'The following mathematical definitions may use operations without executable algorithms.',
'section':'Begin a local scope for settings or declarations.',
'open':'Use names from this namespace without repeating the prefix.',
'Classical':'Classical logical tools, including choice and excluded middle.',
'notation':'Define a shorter way of writing an expression.',
'abbrev':'An abbreviation that Lean can readily unfold.',
'structure':'Define a record by listing its fields.',
'where':'The fields of the record follow.',
'instance':'Supply an implementation of notation or an operation for a type.',
'OfNat':'Interpret a numeral in the requested type.',
'NatCast':'Convert a natural number to an element of this type.',
'Add':'An addition operation.','Mul':'A multiplication operation.','Div':'A division operation.',
'Neg':'A negation operation.','Sub':'A subtraction operation.',
'Nat':'Natural numbers 0, 1, 2, … .','Rat':'Exact rational numbers.',
'Real':'A real number. The standalone version identifies rational sequences with the same limit.',
'Complex':'A complex number, represented by two real coordinates.',
'Cauchy':'Terms of the sequence become arbitrarily close to one another in the tail.',
'CauchySeq':'A rational sequence together with evidence that it is Cauchy.',
'sameLimit':'Two sequences are equivalent when their difference tends to zero.',
'Quot':'Form a quotient type, identifying related representatives.',
'Quot.mk':'Construct a quotient element from a representative.',
'choose':'Select a witness whose existence has been proved.',
'rep':'Choose one rational sequence representing this real number.',
'ofRat':'Represent a rational as a constant sequence.',
'limitRat':'Represent the limit of a rational Cauchy sequence, using zero if the Cauchy test fails.',
'approx':'Choose an approximation with error at most 1/(n+1).',
'limit':'Take the limit of a converging sequence by rational diagonal approximations.',
'partialSum':'Add the terms with indices 0 through N−1.',
'expTerm':'The nth term of the exponential Taylor series.',
'logTerm':'The term t^(j+1)/(j+1), with t = k/(k+1).',
'row':'The first entry of the nth difference row divided by n+1.',
'power':'The positive integer k+1 raised to 1−s.',
'diff':'A finite difference in the reference number system.',
'SumsTo':'The sequence of complex partial sums converges to the stated value.',
'RatConverges':'Convergence of a rational sequence to the given reference real.',
'ConvergesC':'Convergence in the real and imaginary coordinates.',
'toComplex':'Send both real coordinates to the corresponding reference numbers.',
'toReal':'Identify a real number with the reference real given by the same Cauchy sequence.',
'|':'A case in a recursive definition or an induction.',
'//':'A subtype. Its elements carry both a value and a proof of the required property.',
'↑':'Convert a value into the required number system.',
'⁻¹':'Multiplicative inverse.',
'ε':'A positive error tolerance.',
'∈':'Membership in a set.','∑':'Sum over a finite collection.',
'rfl':'Prove equality by reducing both sides to the same expression.',
'Type':'A universe of data types.',
'·':'Work on the next proof goal.',
'?_':'A proof obligation left for the next tactic.',
'1 / 2':'The critical line has horizontal coordinate one half.'
};
Object.assign(tips,{
'Main':'Main imports the compact project. New.Main specifically supplies the results used by the public entry point.',
'New':'The namespace for the compact project’s main argument.',
'zeta_zeros_on_line':'Deduce the critical-line statement for ζ from the project’s nonvanishing theorem for Dirichlet L-functions.',
'grh':'The upstream result excluding zeros to the right of ½ for the relevant L-functions, with the pole exception.',
'riemannZeta_eq_zero_re':'The published theorem with the conditions on a zero spelled out explicitly.',
'RiemannZetaZerosOnLine':'The same conclusion expressed in the project’s Statements.lean with an explicit cast from natural numbers.',
'LFunction_ne_zero_of_half_lt_re':'The nonvanishing result for Dirichlet L-functions in the half-plane to the right of ½, except for a possible pole.',
'DirichletLNonvanishingRightOfHalf':'The formal proposition excluding zeros in that half-plane.',
'LFunction_eq_zero_re':'The published theorem on zeros of Dirichlet L-functions in the critical strip.',
'DirichletLZerosOnLine':'For each Dirichlet character, zeros strictly inside the critical strip have real part ½.',
'zeros_on_line':'Pass from nonvanishing in the right half of the strip to the full critical-line statement.',
'LFunction_eq_zero_re_of_isPrimitive':'Restrict the theorem to primitive Dirichlet characters.',
'PrimitiveDirichletLZerosOnLine':'The critical-line proposition for primitive Dirichlet characters.',
'χ':'A Dirichlet character modulo N. Its L-function generalizes ζ.',
'↦':'Send the given input to the expression that follows.',
'Init':'Lean’s built-in starting library.','Data':'Built-in data types and operations.','Lemmas':'Previously proved facts, here about rational arithmetic.',
'a':'A local sequence or coefficient function.','N':'A natural number, used as a term count or threshold.','abs':'Absolute value, measuring distance from zero.',
'b':'A second Cauchy sequence.','val':'The data in a subtype, here the underlying sequence.',
'q':'A local number whose type is specified by the binder.','mk':'Make a value of the named type from the supplied data.',
'hε':'The assumption that the tolerance ε is positive.','rwa':'Rewrite, then finish the goal using a matching assumption.',
'sub_self':'Subtracting a number from itself gives zero.','abs_zero':'The absolute value of zero is zero.',
'h':'Local evidence of a condition, such as a Cauchy bound or a sum identity.',
'x':'A number or sequence supplied to this definition.','exists_rep':'Every quotient element has at least one representative.',
'y':'The second operand of a real operation.','pos':'Proof that the chosen tolerance is positive.',
'inv_pos':'The inverse of a number is positive exactly when that number is positive.',
'natCast_pos':'Converting a positive natural number preserves positivity.',
'succ_pos':'Every natural number plus 1 is positive.','property':'The proof part of a subtype, here the Cauchy condition.',
'z':'A complex number.','w':'The second operand of a complex operation.',
'd':'The squared modulus of the denominator.','α':'An arbitrary type with zero and addition.',
'S':'The sequence of partial sums.','t':'The ratio k/(k+1), always in [0,1).',
'term':'One summand at the given index.','FromSeries':'The namespace for the new analytic continuation argument.',
'tail':'The sum after removing the initial zero term.','LSeries':'Mathlib’s theory of Dirichlet series.',
'Finset':'A finite set.','range':'The natural numbers from 0 up to, but excluding, the bound.',
"hasSum_nat_add_iff'":'Relate the sum of a sequence to the sum after discarding its first few terms.',
'sum_range_one':'A sum over the range ending just before 1 is its term at 0.',
'term_zero':'In Mathlib’s L-series convention the zeroth term is zero.',
'sub_zero':'Subtracting zero leaves a number unchanged.','at':'Apply the preceding operation to the named hypothesis.',
'convert':'Use an existing proof, reducing the differences in types to equality goals.',
'using':'Specify an input proof or how far the tactic should decompose an expression.',
'with':'Introduce local names or separate proof cases.','term_of_ne_zero':'Evaluate a nonzero-index L-series term using its defining formula.',
'succ_ne_zero':'A natural number plus 1 is never zero.','Set':'A collection of elements satisfying a membership condition.',
'EqOn':'Two functions have equal values at each point of this set.',
'isConnected_compl_singleton_of_one_lt_rank':'A real vector space of dimension greater than one stays connected when one point is removed.',
'rank_real_complex':'The complex plane has dimension two over the real numbers.',
';':'Run the next tactic in sequence.','exact_mod_cast':'Use a proof after normalizing conversions between number types.',
'one_lt_two':'The natural number 1 is less than 2.','isPreconnected':'Take the connectedness property without requiring the nonemptiness proof.',
'mem_compl_singleton_iff':'A point belongs to the complement of a singleton precisely when it differs from the excluded point.',
'analyticOnNhd':'Complex differentiability on an open set gives analyticity near each point.',
'isOpen_compl_singleton':'The plane with one point removed is open.',
'isOpen_lt':'A strict inequality between continuous real functions defines an open set.',
'continuous_const':'A constant function is continuous.','continuous_re':'Taking the real part is continuous.',
'only':'Limit simplification to the listed rules.','mem_setOf_eq':'Turn membership in a set into its defining condition.',
'mem_nhds':'An open set containing the indicated point is a neighborhood of it.',
'checks':'The project’s local comparison modules.','Comparison':'The namespace for the map between the two number systems.',
'local':'Keep this setting within the current scope.','attribute':'Assign properties to an existing declaration.',
'instance_reducible':'Allow the instance to be unfolded during inference.','instSub':'The subtraction operation on complex numbers.',
'sum':'A finite sum from index zero to one below the given bound.','A':'An arbitrary type equipped with the requested operations.',
'ofReal':'Regard a real number as a complex number with imaginary part zero.',
'log':'The reference natural logarithm.','induction':'Prove the base case and the step from n to n+1.',
'zero':'The base case at zero.','succ':'The induction step from n to n+1.','ih':'The induction hypothesis at the preceding index.',
'limitC_correct':'The complex coordinate limits are preserved by the comparison map for converging sequences.',
'u':'The sequence supplied to the limit theorem.','funext':'Prove equality of functions by equality at every input.',
'ext':'Prove equality of complex numbers by comparing both coordinates.',
'change':'Restate the goal in a form equal by unfolding definitions.',
'limitRat_correct':'The limit of the rational sequence represents the required real number.',
'congrArg':'Apply the same function to both sides of an equality.',
'generalizing':'Keep the listed variable arbitrary during induction.',
'toComplex_injective':'Equal images under the complex-number map imply equal inputs.',
'obtain':'Extract witnesses or component facts from a proof.',
'eq':'A local equality relating the rescaled series to ζ.',
'unfold':'Replace a name by its definition.','ht':'Evidence about corresponding summands or the excluded negative even integers.',
'if_neg':'Use the second branch because the condition is false.',
'pole_iff':'The comparison map preserves and reflects exclusion of 1.',
'Ne':'Inequality is the negation of equality.',
'trivial_iff':'Being a negative even integer is the same in both number systems.',
'exists_congr':'Transfer existence by proving equivalent conditions for each witness.',
'map':'A local identity for the comparison map.',
'line_iff':'The critical-line condition is the same in both number systems.',
'toReal_injective':'Equal images of reals imply equal original reals.',
'hzero':'A hypothesis that the zeta value is zero.',
'toComplex_surjective':'Every reference complex number has a preimage.',
'mt':'Modus tollens. From A implying B and the negation of B, infer the negation of A.'
});

const views={
  claim:['RiemannHypothesis.lean',138,143,'Definition','Read each arrow as “if”. There are three conditions and one conclusion. This file defines RH using only Lean 4.33.1.'],
  hasse:['RiemannHypothesis.lean',119,135,'Definition','The recursion subtracts neighbors. The series uses the first entry of each row. The value at the pole plays no role in RH.'],
  main:['evidence/compact/Main.lean',1,4,'Published result','This is the actual compact entry point covered by the MIT log. Its one-line proof uses the imported New.Main development. Download the project to see all dependencies.'],
  mathlib:['evidence/compact/RiemannZeta.lean',185,186,'Mathlib at 56a00585','These are the original lines from Mathlib. Each anonymous binder (_) supplies one condition, equivalent to an arrow in the standalone statement. Download the complete source for its imports and analytic theorems.'],
  series:['FromSeries.lean',45,55,'New proof file','The last line uses the published theorem. Open the full file to inspect Continues and unique. This file still needs a Lean 4.35.0 build with the proof project.'],
  compare:['checks/Equivalence.lean',144,153,'Checked locally','Lean checked this implication with three explicit inputs. Open the full file to read each input.']
};
const keywords='import def theorem by intro apply rw rfl have private exact end let if then else abbrev namespace section instance where open noncomputable structure notation fun refine simp simpa #print #check'.split(' ');
const tip=$('#tooltip'), pre=$('#leanView'), code=pre.querySelector('code');
let selected='claim',full=false,shown='',tokens=[],active=null;
function hide(){
  tip.hidden=true;
  if(active){active.classList.remove('selected');active.removeAttribute('aria-describedby');active=null}
}
function show(t){
  hide();active=t;t.classList.add('selected');
  tip.replaceChildren(el('strong',t.textContent),document.createTextNode(t.dataset.tip));
  tip.hidden=false;t.setAttribute('aria-describedby','tooltip');
  const r=t.getBoundingClientRect(),a=tip.getBoundingClientRect();
  const x=Math.min(innerWidth-a.width-10,Math.max(10,r.x+r.width/2-a.width/2));
  tip.style.left=x+'px';
  tip.style.top=(r.y>a.height+15?r.y-a.height-9:Math.min(innerHeight-a.height-10,r.bottom+10))+'px';
}
function readToken(str,line){
  if(str==='n'&&selected==='mathlib')return 'A natural number. The cast into ℂ is inferred from multiplication in this expression.';
  if(str==='_'&&selected==='mathlib')return 'An unnamed proof of the following condition. Each such binder acts like an implication.';
  if(str==='N'&&selected==='main')return 'The positive integer modulus of the Dirichlet character.';
  if(str==='unique'&&line.includes(').unique'))return 'A convergent series has only one sum. The two claimed values must agree.';
  if(str==='f'&&selected==='series')return 'Any complex function satisfying the series and analyticity conditions.';
  if(str==='hf'&&selected==='series')return 'Evidence that f satisfies both parts of Continues.';
  if(str==='n'&&line.includes('¬'))return 'The integer n starts at 0, so −2(n+1) runs through −2, −4, −6, … .';
  if(str==='→'&&/ℂ → ℂ|ℕ →|→ ℚ|→ ℝ|→ α/.test(line))return 'A function type. The part before the arrow is the input type and the part after it is the output type.';
  if(str==='/'&&line.includes('re ='))return 'Real division. The two numerals in 1 / 2 are interpreted as real numbers.';
  if(str==='riemannZeta'&&['series','mathlib'].includes(selected))return 'Mathlib’s zeta function. The existence and uniqueness lemmas identify it with any continuation of the series.';
  if(str==='riemannZeta'&&['claim','hasse'].includes(selected))return 'The standalone ζ defined with Hasse’s series. For mathematical purposes s = 1 is excluded.';
  if(tips[str])return tips[str];
  if(/^map_|^complex_/.test(str))return 'A comparison lemma showing which operation is preserved when sending numbers to the reference system.';
  if(/^h/.test(str))return 'A local proof or hypothesis. Its type is given by the corresponding binder or proof step.';
  if(/^".*"$/.test(str))return 'The printed symbol introduced by this notation declaration.';
  return /^[a-zA-Zα-ω]{1,2}$/.test(str)?'A local variable. Its type comes from the surrounding definition.':'A name from this declaration or an imported module. Read it with the arguments that follow.';
}
function renderCode(){
  hide();
  const [file,start,end,kind,desc]=views[selected], all=audit.sources[file].trimEnd().split('\n');
  const lo=full?1:start,hi=full?all.length:end,lines=all.slice(lo-1,hi);
  shown=lines.join('\n')+'\n';
  $('#filename').textContent=file.split('/').pop();$('#filename').href=file;$('#download').href=file;
  $('#kind').textContent=kind;$('#description').textContent=desc;
  $('#lines').textContent='Lines '+lo+'–'+hi;
  $('#whole').hidden=selected==='mathlib';
  $('#whole').textContent=full?'Excerpt':'Full file';
  $$('.tabs button').forEach(b=>b.setAttribute('aria-pressed',String(b.dataset.view===selected)));
  code.replaceChildren();let comment=false;
  lines.forEach((s,i)=>{
    const line=el('span','','line');line.dataset.n=lo+i;
    if(comment||s.trimStart().startsWith('/-')||s.trimStart().startsWith('--')){
      line.append(el('span',s||' ','comment'));comment=(comment||s.includes('/-'))&&!s.includes('-/');
    }else{
      const pieces=s.match(/--.*|".*?"|#print|#check|:=|=>|\/\/|⁻¹|\?_|[\p{L}_][\p{L}\dₕ_']*|\d+|\s+|./gu)||[' '];
      pieces.forEach(w=>{
        if(w.trim()===''){line.append(document.createTextNode(w));return}
        if(w.startsWith('--')){line.append(el('span',w,'comment'));return}
        const cls=keywords.includes(w)?'kw':/^[A-Zℂℚℕℝ]|^riemann|^onLine|^continuation|^equivalent/.test(w)?'ident':/^[=∀∃→↔≠¬∧<^≤]/.test(w)?'op':'';
        const t=el('span',w,'tok '+cls);
        t.tabIndex=-1;t.dataset.tip=readToken(w,s);
        line.append(t);
      });
    }
    code.append(line);
  });
  tokens=$$('.tok');tokens[0].tabIndex=0;
  pre.scrollTop=0;pre.scrollLeft=0;
}
code.addEventListener('pointerover',e=>{if(e.pointerType==='mouse'&&e.target.matches?.('.tok'))show(e.target)});
code.addEventListener('pointerout',e=>{if(e.pointerType==='mouse')hide()});
code.addEventListener('focusin',e=>{if(e.target.matches?.('.tok'))show(e.target)});
code.addEventListener('focusout',hide);
document.addEventListener('click',e=>{if(e.target.matches?.('.tok'))show(e.target);else hide()});
addEventListener('scroll',hide,{passive:true});addEventListener('resize',hide);pre.addEventListener('scroll',hide);
document.addEventListener('keydown',e=>{
  if(e.key==='Escape'){hide();return}
  if(!e.target.matches?.('.tok'))return;
  if(['ArrowRight','ArrowLeft','Enter',' '].includes(e.key)){
    e.preventDefault();
    let i=tokens.indexOf(e.target)+(e.key==='ArrowRight'?1:e.key==='ArrowLeft'?-1:0);
    if(!tokens[i])return;
    tokens.forEach(t=>t.tabIndex=-1);tokens[i].tabIndex=0;tokens[i].focus();show(tokens[i]);
  }
});
$$('.tabs button').forEach(b=>b.onclick=()=>{selected=b.dataset.view;full=false;renderCode()});
$('#whole').onclick=()=>{full=!full;renderCode()};
$('#copyLean').onclick=()=>copyText(shown);
renderCode();
