// size: 2000x1100
// out: images/stage9/one_big_table/01_star_to_wide.png
// Reader gets: the star flattens into one wide table of bookings, and listings nobody booked are not in it.
const box=(name,x,y,w)=>{rect(x,y,w,110,{fill:'#fff',fillStyle:'solid'});text(name,x+w/2,y+68,40);};
text('star schema',420,90,54);
text('obt_bookings',1330,90,54);
line(420,480,230,260);line(420,480,610,260);line(420,480,420,760);
box('dim_guest',60,200,330);
box('dim_listing_history',430,200,420);
box('fct_bookings',240,440,360);
box('dim_date',270,720,300);
arrow([[660,500],[760,470],[860,495]],{stroke:BLUE});
text('flatten',760,420,40,'middle',BLUE);
rect(890,200,900,560,{fill:'#fff',fillStyle:'solid'});
[['booking_id','44'],['booked_on','2020-01-04'],['guest_country','Singapore'],['city_name','Hanoi'],['room_type','entire home'],['amount_vnd','1500000']].forEach(([k,v],i)=>{
  const y=280+i*90;
  text(k,940,y,40,'start',GREY);text(v,1370,y,40,'start');
  line(910,y+30,1770,y+30,{strokeWidth:1.6});
});
text('one row per booking',1340,830,40);
highlight(930,860,860,150);
text("?",1900,910,90);
[[950,'23  Hidden Alley'],[1380,'24  Blue Door']].forEach(([x,s])=>{
  rect(x,875,390,120,{strokeLineDash:[14,10]});
  text(s,x+195,925,38);text('no bookings',x+195,975,38);
});
text('not in the table',620,950,42);
arrow([[790,935],[860,920],[925,930]]);
signature();
