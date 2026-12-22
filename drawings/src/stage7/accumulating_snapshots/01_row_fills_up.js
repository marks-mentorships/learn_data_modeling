// size: 2000x1100
// out: images/stage7/accumulating_snapshots/01_row_fills_up.png
// Reader gets: one booking is one row whose date cells fill in as the steps happen.
const box=(x,y)=>rect(x,y,290,110,{fill:'#fff',fillStyle:'solid'});
['booked','confirmed','checked in','checked out','cancelled'].forEach((h,i)=>text(h,575+i*300,90,44));
const row=(y,vals,hi)=>vals.forEach((v,i)=>{box(430+i*300,y);if(i===hi)highlight(445+i*300,y+20,260,70);if(v)text(v,575+i*300,y+72,46);});
text('booking 44',60,90,48,'start');
[['on jan 4',['jan 4','jan 4','','','']],['on jan 14',['jan 4','jan 4','jan 14','','']],['on jan 15',['jan 4','jan 4','jan 14','jan 15','']]].forEach(([d,v],j)=>{
  const y=130+j*190;text(d,370,y+72,46,'end');
  row(y,v,[-1,-1,3][j]);});
arrow([[130,250],[85,375],[130,500]],{stroke:BLUE});
text('same row, updated',60,690,44,'start',BLUE);
line(60,730,1940,726,{strokeWidth:2,stroke:GREY});
text('booking 45',60,815,48,'start');text('on jan 9',370,932,46,'end');
row(860,['jan 8','','','','jan 9']);
text('cancelled: these stay empty',1175,1040,44);
signature();
