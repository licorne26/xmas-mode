'use strict';
const $ = selector => document.querySelector(selector);
const frame = $('iframe');
const effects = ['snow','lights','caps','hat'];
const levels = [...document.querySelectorAll('.intensity button')];
const form = $('form');
const dialog = $('dialog');
const motion = matchMedia('(prefers-reduced-motion: reduce)');
let app = false, light = false, intensity = 'medium', handle;
const checked = name => $('#'+name).checked;
const press = (node,value) => node.setAttribute('aria-pressed',String(value));

function fit() {
  const box = $('.frame');
  const width = app ? 402 : 1320;
  const scale = box.clientWidth / width;
  if (!scale) return;
  frame.width = width;
  frame.height = Math.ceil(box.clientHeight / scale);
  frame.style.transform = 'scale('+scale+')';
}

function render() {
  const enabled = checked('enabled');
  $('fieldset').disabled = !enabled;
  levels.forEach(button => {
    button.disabled = !checked('snow');
    press(button,button.textContent.toLowerCase() === intensity);
  });
  $('#motion').hidden = !motion.matches || !enabled || !(checked('snow') || checked('lights'));
  press($('#theme'),light);
  press($('#web'),!app);
  press($('#app'),app);
  $('.view').classList.toggle('mobile',app);
  $('#kind').textContent = app ? 'App mockup' : 'Live website preview';
  $('#copy span').textContent = 'Copy prompt';
  fit();
  const doc = frame.contentDocument;
  if (!doc?.body || !frame.contentWindow.XmasMode) return;
  (app ? doc.body : doc.documentElement).classList.toggle('light',light);
  handle?.destroy();
  handle = frame.contentWindow.XmasMode.init({
    force: enabled, toggle: false, persist: false, intensity,
    snow: checked('snow'), lights: checked('lights') && (app ? 'header' : '.top'),
    hat: checked('hat') && '[data-xmas-hat]', caps: checked('caps') && '[data-xmas-cap]'
  });
}

function switchView(next) {
  if (app === next) return render();
  handle?.destroy();
  handle = null;
  app = next;
  frame.title = app ? 'CoachKova app mockup' : 'CoachKova live website preview';
  frame.src = app ? 'playground/app.html' : 'examples/web-demo/index.html?playground';
}

function loaded() {
  const doc = frame.contentDocument;
  if (!doc?.body || !frame.contentWindow.XmasMode) return;
  if (!app) {
    doc.querySelector('#theme').hidden = true;
    doc.querySelectorAll('a').forEach(a => { a.target='_blank'; a.rel='noopener'; });
  }
  doc.documentElement.style.overflow = 'hidden';
  render();
}

frame.addEventListener('load',loaded);
loaded();
new ResizeObserver(fit).observe($('.frame'));
form.onchange = render;
motion.addEventListener('change',render);
$('#web').onclick = () => switchView(false);
$('#app').onclick = () => switchView(true);
$('#theme').onclick = () => { light = !light; render(); };
$('#reset').onclick = () => { form.reset(); light = false; intensity = 'medium'; switchView(false); };
levels.forEach(button => button.onclick = () => {
  intensity = button.textContent.toLowerCase();
  render();
});

function promptText() {
  const target = app ? 'SwiftUI app' : 'website';
  const names = [intensity+' snowfall','string lights below the header','snow caps on prominent cards','a Santa hat on the logo'];
  const selected = names.filter((_,i) => checked(effects[i]));
  if (!checked('enabled') || !selected.length)
    return 'Use $xmas-mode to turn off all Christmas decorations in my '+target+'. Keep the existing layout unchanged.';
  return 'Use $xmas-mode on my '+target+'. Include only these effects — '+selected.join(', ')+'. Preserve my colors and layout. Show decorations December 1 through January 6, respect Reduce Motion and remember the user’s off switch. Check that controls stay accessible.';
}

function show(install) {
  $('#dialog-title').textContent = install ? 'Install xmas-mode' : 'Your prompt';
  $('#help').textContent = install ? 'Run this in your project folder. Then copy your prompt into Codex or Claude Code.' : 'Paste into Codex or Claude Code after installing the skill. The preview theme does not change your project colors.';
  $('pre').textContent = install ? 'npx skills add licorne26/xmas-mode' : promptText();
  $('#copyText').textContent = install ? 'Copy command' : 'Copy prompt';
  dialog.showModal();
}
async function copy(node,text) {
  try {
    await navigator.clipboard.writeText(text);
    node.textContent = 'Copied ✓';
  } catch {
    if (!dialog.open) show(false);
    const selection = window.getSelection();
    selection.selectAllChildren($('pre'));
    $('#help').textContent = 'Select and copy the text below.';
  }
}
$('#install').onclick = () => show(true);
$('#inspect').onclick = () => show(false);
$('#copy').onclick = () => copy($('#copy span'),promptText());
$('#copyText').onclick = () => copy($('#copyText'),$('pre').textContent);
$('#close').onclick = () => dialog.close();

// Static winter landscape. Motion stays inside the preview.
function landscape() {
  const canvas = $('#sky'), c = canvas.getContext('2d');
  const w = canvas.clientWidth, h = canvas.clientHeight;
  const scale = Math.min(2,devicePixelRatio);
  canvas.width = w*scale; canvas.height = h*scale;
  c.scale(scale,scale);
  let seed = 12;
  const random = () => (seed = seed*16807%2147483647)/2147483647;
  for(let i=0;i<w*h/1850;i++) {
    const x=random()*w,y=random()*h,r=random()**5*1.6+.4;
    c.fillStyle='rgba(238,246,255,'+(.15+random()*.72)+')';
    c.beginPath(); c.arc(x,y,r,0,Math.PI*2); c.fill();
    if(r>1.8) { c.fillRect(x-.5,y-5,1,10); c.fillRect(x-4,y-.5,8,1); }
  }
  for(let j=0;j<3;j++){
    c.fillStyle=['#284b68','#14334e','#091f34'][j];
    for(let x=-25;x<w+25;x+=5+random()*15){
      const size=(65+random()*110)*(1-j*.1);
      const y=h-190+j*79+Math.sin(x/135+j)*39-size;
      for(let k=0;k<8;k++){
        const a=(k+1)*size/44,t=y+k*size/10;
        c.beginPath();c.moveTo(x,t);c.lineTo(x-a,t+size*.3);c.lineTo(x,t+size*.25);c.lineTo(x+a,t+size*.3);c.fill();
      }
      c.fillRect(x-size*.16,y+size,size*.32,400);
    }
  }
}
new ResizeObserver(landscape).observe(document.body);
