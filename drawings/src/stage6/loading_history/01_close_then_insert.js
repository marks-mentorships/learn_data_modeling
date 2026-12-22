// size: 2000x1200
// out: images/stage6/loading_history/01_close_then_insert.png
// Reader gets: step 1 closes the current row, step 2 adds a new open row, a second run does nothing.
const col=[520,800,1100,1420,1730];
['key','price','valid_from','valid_to','is_current'].forEach((s,i)=>text(s,col[i],80,40,'middle',GREY));
const row=(y,v)=>{rect(420,y,1480,90);v.forEach((s,i)=>text(s,col[i],y+60,46));};
const label=(s,y)=>text(s,60,y,48,'start');
label('before',180);
row(120,['6','1,150,000','2020-04-15','9999-12-31','true']);
label('1. close',375);
row(320,['6','1,150,000','2020-04-15','2020-07-01','false']);
label('2. insert',590);
highlight(435,645,1450,75);
row(520,['6','1,150,000','2020-04-15','2020-07-01','false']);
row(640,['41','1,250,000','2020-07-01','9999-12-31','true']);
arrow([[200,205],[230,270],[200,320]]);
arrow([[200,400],[230,470],[200,535]]);
text('listing 3, export of 2020-07-01',1160,850,46,'middle',GREY);
arrow([[760,1050],[640,960],[780,910],[900,960],[820,1040]],{stroke:BLUE});
text('run both steps again: nothing changes',950,1010,50,'start',BLUE);
signature();
