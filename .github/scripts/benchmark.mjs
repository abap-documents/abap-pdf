// One process per page count so that peak RSS is independent across trials.
import {execFileSync} from 'node:child_process';
import fs from 'node:fs';
import {fileURLToPath} from 'node:url';
import assert from 'node:assert/strict';
const count = Number(process.argv[2]);
if (!count) {
  console.log('pages,elapsed_ms,peak_process_kib,pdf_bytes');
  for (const n of [1,10,100,1000]) {
    execFileSync(process.execPath,[fileURLToPath(import.meta.url), String(n)], {stdio:'inherit'});
  }
} else {
  const {initializeABAP} = await import('../../node/output/init.mjs');
  await initializeABAP();
  const {zabapdoc_cl_adoc_pdf: PDF} = await import('../../node/output/project/zabapdoc_cl_adoc_pdf.clas.mjs');
  const text = s => new abap.types.String().set(s);
  const number = n => abap.IntegerFactory.get(n);
  const start = performance.now();
  const pdf = (await PDF.create({unit:text('mm')})).get();
  const regular = await pdf.font({});
  const bold = await pdf.font({name:text('Helvetica-Bold')});
  for (let i=1;i<=count;i++) {
    const page = (await pdf.add_page({})).get();
    await page.set_font({font:bold,size:number(18)});
    await page.text({x:number(20),y:number(25),val:text('ACME  /  Dispatch report')});
    await page.set_font({font:regular,size:number(11)});
    for (let row=0; row<12; row++) {
      await page.text({x:number(20),y:number(45+row*12),val:text('Order ' + (4500000000 + (i-1)*12 + row))});
      await page.text({x:number(130),y:number(45+row*12),val:text((row+1)*25 + ' units')});
    }
    await page.text({x:number(20),y:number(275),val:text('Page ' + i + ' of ' + count)});
  }
  const bytes = (await pdf.render({})).get();
  const elapsed = Math.round(performance.now()-start);
  assert.equal((await pdf.page_count({})).get(),count);
  assert.ok(bytes.startsWith('25504446'));
  if (count === 10) fs.writeFileSync('node/output/report.pdf',Buffer.from(bytes,'hex'));
  console.log([count,elapsed,process.resourceUsage().maxRSS,bytes.length/2].join(','));
}
