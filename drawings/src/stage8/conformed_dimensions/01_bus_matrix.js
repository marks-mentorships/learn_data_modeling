// size: 2000x1100
// out: images/stage8/conformed_dimensions/01_bus_matrix.png
// Reader gets: bookings and tickets share date, guest and listing, so they can be compared by them.
highlight(70,235,1860,250);
const col=[730,1170,1640];
['dim_date','dim_guest','dim_listing_history'].forEach((s,i)=>text(s,col[i],170,48));
text('process',120,170,46,'start',GREY);
[210,360,510,660,810].forEach(y=>line(80,y,1920,y+2,{strokeWidth:2}));
line(500,110,502,810,{strokeWidth:2.4});
['bookings','tickets','payments','reviews'].forEach((s,i)=>text(s,120,305+i*150,54,'start'));
const mark=(x,y)=>ell(x,y,52,52,{fill:INK,fillStyle:'solid'});
[0,1].forEach(r=>col.forEach(x=>mark(x,285+r*150)));
[585,735].forEach(y=>{mark(col[0],y);text('via booking',col[1],y+14,42,'middle',GREY);text('via booking',col[2],y+14,42,'middle',GREY);});
text('a filled circle: the process has this dimension',1000,930,48);
signature();
