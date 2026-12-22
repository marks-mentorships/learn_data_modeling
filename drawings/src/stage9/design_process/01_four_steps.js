// size: 2000x900
// out: images/stage9/design_process/01_four_steps.png
// Reader gets: four questions in a fixed order, each with its answer for payments.
const steps=[['1. process',['a guest','pays']],['2. grain',['one row','per payment']],['3. dimensions',['date','guest','listing version','kind']],['4. measures',['amount_vnd']]];
steps.forEach(([name,answer],i)=>{
  const x=60+i*490;
  rect(x,130,390,120,{fill:'#fff',fillStyle:'solid'});
  if(i===1)highlight(x+10,140,370,100);
  text(name,x+195,208,48);
  arrow([[x+195,265],[x+190,300],[x+195,340]]);
  lines(answer,x+195,410,44,66,'middle');
  if(i<3)arrow([[x+400,190],[x+440,180],[x+480,190]],{stroke:i===0?BLUE:INK});
});
text('payment 59:   booking 44   2020-01-04   full   1500000',1000,760,44);
signature();
