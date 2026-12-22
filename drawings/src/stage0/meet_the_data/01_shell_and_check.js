// size: 2000x1150
// out: images/stage0/meet_the_data/01_shell_and_check.png
// Reader gets: the shell keeps a file you can look around in, but v checks your .sql file in a new database every time.
rect(60,60,880,800);
text('play.py',500,140,56);
text('a file you can look around in',500,205,44);
person(250,780,{s:0.62,pose:'point',look:1,to:[440,430],mood:'happy'});
rect(440,320,450,170,{fill:'#fff',fillStyle:'solid'});
text('you type SQL',665,385,42);
text('FROM app.bookings;',665,450,36,'middle',GREY);
cyl(520,580,290,220);
text('first_table',665,690,36);text('.duckdb',665,735,36);
arrow([[665,500],[660,540],[665,570]]);
rect(1060,60,880,800);
text('press v',1500,140,56);
highlight(1140,167,720,56);
text('a new database every time',1500,207,44);
['1  load the app tables','2  build earlier tables','3  run your file','4  check your tables'].forEach((s,i)=>{
  const y=270+i*145;
  rect(1190,y,620,95,{fill:'#fff',fillStyle:'solid'});
  text(s,1500,y+62,42);
  if(i<3)arrow([[1500,y+103],[1498,y+120],[1500,y+138]]);
});
rect(620,970,760,110);
text('exercises/stage0/first_table.sql',1000,1038,40);
arrow([[660,960],[560,920],[500,875]]);
text('.read',450,950,40);
arrow([[1340,960],[1440,920],[1500,875]],{stroke:BLUE});
text('v',1545,950,48,'middle',BLUE);
signature();
