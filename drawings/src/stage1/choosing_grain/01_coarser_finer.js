// size: 2000x1200
// out: images/stage1/choosing_grain/01_coarser_finer.png
// Reader gets: one booking can be summed up (coarser) or split into nights (finer) without changing its money.
const box=(x,y,w,h)=>rect(x,y,w,h,{fill:'#fff',fillStyle:'solid'});
box(620,80,760,180);
text('listing 8, 36 bookings',1000,152,46);text('76,100,000 vnd',1000,222,50);
arrow([[1000,440],[985,360],[1000,280]]);
text('coarser: group by',1050,370,44,'start');
box(560,460,880,180);
text('booking 43',1000,532,52);text('5 nights   3,000,000 vnd',1000,605,46);
arrow([[1000,660],[985,740],[1000,820]],{stroke:BLUE});
text('finer: split',1050,750,44,'start',BLUE);
['jan 13','jan 14','jan 15','jan 16','jan 17'].forEach((d,i)=>{const x=90+i*370;
  box(x,840,330,170);text(d,x+165,910,46);text('600,000',x+165,975,46);});
highlight(590,1055,820,85);
text('5 rows, still 3,000,000',1000,1115,54);
signature();
