// size: 2000x1100
// out: images/stage3/date_dimension/01_two_roles.png
// Reader gets: one dim_date table, joined twice: once for the booking day and once for the check-in day.
const box=(x,y,w,h)=>rect(x,y,w,h,{fill:'#fff',fillStyle:'solid'});
text('fct_bookings',380,200,54);
text('dim_date',1500,200,54);
box(60,420,640,300);
text('booking_id  44',380,480,42);
text('booked_date_key  20200104',380,565,42);
text('check_in_date_key  20200114',380,665,42);
arrow([[715,550],[900,460],[1100,465]],{stroke:BLUE});
arrow([[715,655],[900,710],[1100,715]]);
text('role: booked',885,370,42,'middle',BLUE);
text('role: check-in',885,800,42);
box(1110,260,820,600);
const col=[1260,1540,1790];
['date_key','day_name','is_weekend'].forEach((s,i)=>text(s,col[i],330,38,'middle',GREY));
line(1130,360,1910,362,{strokeWidth:2});
text('...',1520,402,50);
highlight(1125,430,790,90);
['20200104','Saturday','true'].forEach((s,i)=>text(s,col[i],490,46));
text('...',1520,610,50);
['20200114','Tuesday','false'].forEach((s,i)=>text(s,col[i],730,46));
text('...',1520,825,50);
text('one table, two joins',1000,980,54);
signature();
