// size: 2000x1150
// out: images/stage2/star_schema/01_chain_to_star.png
// Reader gets: three joins along a chain become one join to a wide dim_listing that carries city, region and country.
const solid={fill:'#fff',fillStyle:'solid'};
const box=(name,row,x,y,w)=>{rect(x,y,w,140,solid);text(name,x+w/2,y+55,46);text(row,x+w/2,y+112,36,'middle',GREY);};
text('app: a chain',380,80,54); text('star: one join',1390,80,54);
[[260,370],[510,620],[760,870]].forEach(([a,b])=>line(380,a,380,b));
box('bookings','44, listing 2',140,120,480);
box('listings','2, Lake View Studio, city 1',80,370,600);
box('cities','1, Hanoi, North, VN',140,620,480);
box('countries','VN, Vietnam',140,870,480);
arrow([[680,520],[760,480],[850,520]],{stroke:BLUE}); text('flatten',765,450,44,'middle',BLUE);
line(1390,340,1390,500);
box('fct_bookings','44, listing 2, 1,500,000',1100,200,580);
text('listing_id',1430,435,38,'start');
rect(900,500,980,520,solid);
text('dim_listing',1390,570,54);
line(930,600,1850,600,{strokeWidth:2});
highlight(930,808,920,195);
[['listing_id','2'],['title','Lake View Studio'],['room_type','entire home'],['city_name','Hanoi'],['region','North'],['country_name','Vietnam']]
 .forEach(([k,v],i)=>{const y=660+i*64;text(k,960,y,42,'start');text(v,1420,y,42,'start');});
signature();
