// size: 2000x1100
// out: images/stage3/surrogate_keys/01_unknown_member.png
// Reader gets: a booking with a real user finds its guest; a booking with no user or a deleted user finds the -1 row.
const box=(x,y,w,h)=>rect(x,y,w,h,{fill:'#fff',fillStyle:'solid'});
text('bookings',360,100,54);
text('dim_guest',1500,100,54);
arrow([[660,240],[900,250],[1090,295]]);
arrow([[660,500],[880,560],[1090,665]],{stroke:BLUE});
arrow([[660,760],[880,760],[1090,700]]);
[['booking 44','user_id  5',180],['booking 35','user_id  empty',440],['booking 19','user_id  81 (deleted)',700]].forEach(([a,b,y])=>{
  box(70,y,590,140);text(a,365,y+55,46);text(b,365,y+112,40,'middle',GREY);});
const col=[1210,1420,1690];
['guest_key','guest_id','full_name'].forEach((s,i)=>text(s,col[i],200,38,'middle',GREY));
box(1095,230,810,120); ['55','5','Jia Koh'].forEach((s,i)=>text(s,col[i],308,48));
text('...',1500,490,60);
highlight(1105,625,790,110);
rect(1095,620,810,120); ['-1','NULL','Unknown'].forEach((s,i)=>text(s,col[i],698,48));
text('the unknown member',1500,810,46,'middle',BLUE);
text('no match gets -1, never NULL',1000,970,50);
signature();
