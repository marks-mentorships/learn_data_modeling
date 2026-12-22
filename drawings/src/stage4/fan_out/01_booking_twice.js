// size: 2000x1100
// out: images/stage4/fan_out/01_booking_twice.png
// Reader gets: one booking with two payments becomes two rows, and its amount is counted twice.
const box=(x,y,w,h)=>rect(x,y,w,h,{fill:'#fff',fillStyle:'solid'});
text('booking 2',330,190,54);
box(130,420,400,150);
text('amount_vnd',330,478,40,'middle',GREY);
text('3,000,000',330,542,50);
text('its payments',970,190,54);
curve([[530,495],[660,420],[770,350]]);
curve([[530,495],[660,600],[770,670]]);
box(770,270,400,160);box(770,590,400,160);
text('deposit',970,332,42,'middle',GREY);text('900,000',970,394,50);
text('balance',970,652,42,'middle',GREY);text('2,100,000',970,714,50);
arrow([[1210,510],[1270,490],[1340,510]],{stroke:BLUE});
text('join',1275,445,46,'middle',BLUE);
text('joined rows',1650,190,54);
highlight(1500,300,300,80);highlight(1500,620,300,80);
rect(1390,270,520,160);rect(1390,590,520,160);
text('3,000,000',1650,362,54);text('900,000 deposit',1650,424,36,'middle',GREY);
text('3,000,000',1650,682,54);text('2,100,000 balance',1650,744,36,'middle',GREY);
text('sum(amount_vnd) = 6,000,000',1630,880,46);
line(1330,868,1930,858,{strokeWidth:3});
text('the booking is 3,000,000',800,950,50);
signature();
