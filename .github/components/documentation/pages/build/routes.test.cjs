"use strict";
const fs=require("node:fs"),path=require("node:path"),test=require("node:test"),assert=require("node:assert/strict");
const root=path.resolve(__dirname,"../../../../.."),output=path.join(root,"build/github/pages");
const config=require(path.join(root,"config/publishing/pages/main.json"));
const referenceRoutes=fs.readdirSync(path.join(root,config.directory)).filter(name=>name.endsWith(".api.yaml")).map(name=>name.slice(0,-9));
const read=route=>fs.readFileSync(path.join(output,route,"index.html"),"utf8");
test("native article, API index, reference and release notes exist in each locale",()=>{
 for(const locale of config.locales){
  const base=locale==="en"?"":locale.toLowerCase()+"/";
  for(const route of ["","reference",...referenceRoutes,"release-notes"])assert.match(read(base+route),/docs-project-brand/);
  assert.match(read(base+"reference"),/data-docs-layout="index"/);
  for(const route of referenceRoutes)assert.match(read(base+route),/data-api-summary/);
 }
 const records=fs.readdirSync(path.join(root,"releases"),{withFileTypes:true}).filter(e=>e.isDirectory());
 if(!records.length)assert.match(read("release-notes"),/No releases have been authored yet/);
 assert.equal(fs.existsSync(path.join(output,"repository","README","index.html")),false);
});
