// size: 2000x1100
// out: images/stage0/what_is_modeling/01_app_to_star.png
// Reader gets: the same booking, spread over five app tables on the left, is one fact row with three dimensions on the right.
const box=(name,row,x,y,w)=>{rect(x,y,w,140,{fill:'#fff',fillStyle:'solid'});text(name,x+w/2,y+52,44);text(row,x+w/2,y+112,38,'middle',GREY);};
text('app tables',430,90,54);
text('star schema',1470,90,54);
// join lines first, boxes on top
curve([[430,560],[330,490],[250,390]]);
curve([[430,560],[540,480],[640,390]]);
curve([[130,380],[122,610],[130,840]]);
curve([[640,250],[690,560],[680,850]]);
curve([[240,900],[430,925],[680,900]]);
box('users','5  Jia Koh  SG',60,250,380);
box('listings','2  Lake View Studio',470,250,420);
box('bookings','44  user 5  listing 2',220,530,420);
box('countries','SG  Singapore',60,830,360);
box('cities','1  Hanoi  VN',500,830,360);
arrow([[900,600],[985,560],[1080,590]],{stroke:BLUE});
text('copy and',985,480,40,'middle',BLUE);text('rearrange',985,526,40,'middle',BLUE);
curve([[1470,560],[1370,470],[1290,330]]);
curve([[1470,560],[1590,470],[1690,330]]);
curve([[1470,650],[1475,740],[1470,850]]);
box('dim_guest','Jia Koh, Singapore',1050,220,390);
box('dim_listing_history','Lake View Studio, Hanoi',1470,220,480);
box('dim_date','2020-01-04, Saturday',1260,830,420);
rect(1190,520,560,160,{fill:'#fff',fillStyle:'solid'});
highlight(1200,530,540,140);
text('fct_bookings',1470,582,50);
text('44   1 night   1,500,000 vnd',1470,645,40);
signature();
