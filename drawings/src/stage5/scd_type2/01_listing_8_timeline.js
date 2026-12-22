// size: 2000x1000
// out: images/stage5/scd_type2/01_listing_8_timeline.png
// Reader gets: each version starts on the day the one before it ends, and the last one is still open.
const bar=(x1,x2,y,price,room)=>{
  line(x1,y,x2,y,{strokeWidth:6});
  ell(x1,y,34,34,{fill:INK,fillStyle:'solid'});
  text(price,(x1+x2)/2,y-85,50); text(room,(x1+x2)/2,y-32,40,'middle',GREY);
};
const open=(x,y)=>ell(x,y,34,34,{fill:'#fff',fillStyle:'solid'});
text('listing 8: three versions',1000,90,54);
highlight(770,372,300,112);
bar(120,640,320,'600,000','private room'); open(640,320);
bar(640,1200,500,'700,000','entire home'); open(1200,500);
bar(1200,1700,680,'900,000','entire home'); arrow([[1700,680],[1780,678],[1860,680]]);
text('9999-12-31',1850,620,40,'end');
// shared boundaries
line(640,340,640,770,{strokeWidth:1.6}); line(1200,520,1200,770,{strokeWidth:1.6});
line(80,790,1920,790);
[[120,'2019-10-26'],[640,'2020-02-01'],[1200,'2020-05-20']].forEach(([x,d])=>{line(x,775,x,805);text(d,x,860,42);});
arrow([[505,526],[560,520],[615,502]],{stroke:BLUE});
text('2020-02-01 belongs',310,540,40,'middle',BLUE);text('to 700,000 only',310,590,40,'middle',BLUE);
text('filled dot: included    open dot: not included',120,940,40,'start');
signature();
