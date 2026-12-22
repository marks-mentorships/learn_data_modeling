// size: 2000x1100
// out: images/stage5/scd_types/01_type1_vs_type2.png
// Reader gets: type 1 keeps one row and loses the old value; type 2 keeps both, each with dates.
const box=(x,y,w,h)=>rect(x,y,w,h,{fill:'#fff',fillStyle:'solid'});
text('listing 8, Train Street Flat, on 2020-02-01',1000,90,52);
text('type 1: overwrite',420,220,56);
box(90,440,660,240);
text('listing 8',420,500,42);
text('private room',420,635,46,'middle',GREY);
line(270,622,570,618,{strokeWidth:4});
text('entire home',420,570,50);
text('one row. the old value is gone.',420,780,42);
line(880,180,884,950,{strokeWidth:2.4});
text('type 2: add a row',1440,220,56);
box(970,330,940,160);
text('listing 8   private room',1440,395,46);
text('2019-10-26  to  2020-02-01',1440,460,42,'middle',GREY);
box(970,570,940,160);
highlight(1180,590,520,130);
text('listing 8   entire home',1440,635,46);
text('2020-02-01  to  9999-12-31',1440,700,42,'middle',GREY);
arrow([[1330,505],[1300,530],[1330,558]],{stroke:BLUE});
text('new row',1440,545,40,'middle',BLUE);
text('two rows. the past is still there.',1440,830,42);
signature();
