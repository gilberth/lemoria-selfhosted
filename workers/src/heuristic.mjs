// SPDX-License-Identifier: Apache-2.0
// Adaptation of the conservative classification approach in Lemoria Platform
// 0.6.0 intelligence/heuristic.py; see NOTICE. Modified for a Workers runtime.
const rules = [
 ["decision", /\b(decidimos|decid[ií]|decisi[oó]n|acordamos|optamos por|elegimos|we decided|decision:|se opt[oó] por|se acord[oó])\b/iu, .72, .85],
 ["procedural", /\b(c[oó]mo\s+\w+|pasos para|comando|ejecutar|deploy|desplegar|instalar|debe|deben|nunca|siempre|obligatorio|prohibido|must|should|never|always|required)\b/iu, .66, .7],
 ["episodic", /\b(se implement[oó]|se migr[oó]|se despleg[oó]|fall[oó]|se resolvi[oó]|se corrigi[oó]|se actualiz[oó]|desplegamos|migramos|we deployed|we fixed|resolved|failed)\b/iu, .66, .45],
 ["semantic", /^(?:[^,.;:]{2,80}?)\s+(?:es|son|usa|usan|utiliza|utilizan|depende de|is|are|uses|contains|incluye|corre en|runs on)\s+[^.;]{2,160}[.]?$/iu, .65, .5]
];
export function analyze(text, hint) {
 const seen=new Set(), out=[];
 for (const chunk of text.split(/(?<=[.!?])\s+|\n+/u)) {
  const s=chunk.trim().replace(/\s+/gu," ").replace(/^[-•*# ]+/u,"");
  if(s.length<20||s.endsWith("?")||/^(recuerda|nota|piensa|considera|imagina|tal vez|quiz[aá]s|maybe|perhaps)\b/iu.test(s)||seen.has(s))continue;
  const match=rules.find(r=>r[1].test(s));
  if(!match)continue;
  seen.add(s);
  const words=s.split(" ");
  out.push({type:hint||match[0],title:words.slice(0,10).join(" ").slice(0,300),content:s,confidence:match[2],importance:match[3]});
  if(out.length===20)break;
 }
 return out;
}
