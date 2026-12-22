// size: 2000x1000
// out: images/stage6/as_of_joins/01_bookings_on_timeline.png
// Reader gets: each booking falls into the version valid on its booking day; on a change day, the new one.
text('listing 8, three versions',1000,90,54);
text('bookings, placed on the day they were made',1000,190,42,'middle',GREY);
const Y=620;
line(80,Y,1920,Y);
[80,700,1320].forEach(x=>line(x,Y-30,x,Y+210));
highlight(712,Y+30,596,180);
[['private room','600,000','key 13',390],['entire home','700,000','key 14',1010],['entire home','900,000','key 15',1620]].forEach(([a,b,k,x])=>{
  text(a,x,Y+80,46);text(b,x,Y+140,46);text(k,x,Y+195,38,'middle',GREY);});
['from 2019-10-26','from 2020-02-01','from 2020-05-20'].forEach((s,i)=>text(s,[90,710,1330][i],Y+260,38,'start'));
[[43,'2020-01-04',390],[87,'2020-02-01',700],[328,'2020-05-22',1420]].forEach(([id,d,x])=>{
  const c=id===87?BLUE:INK, lx=id===87?760:x;
  text('booking '+id,lx,310,46,'middle',c); text(d,lx,365,40,'middle',GREY);
  arrow([[lx,390],[(lx+x)/2+(id===87?5:0),480],[x,Y-18]],{stroke:c});
  ell(x,Y,30,30,{fill:c,fillStyle:'solid',stroke:c});
});
text('change day: new version',790,480,40,'start',BLUE);
signature();
