// size: 2000x1100
// out: images/stage4/safe_aggregation/01_average_of_rates.png
// Reader gets: averaging two nightly rates gives 1,200,000, but the money divided by the nights gives 750,000.
const night=(x,y,v)=>{rect(x,y,150,120,{fill:'#fff',fillStyle:'solid'});text(v,x+75,y+72,34);};
text('booking 109: 1 night',120,130,50,'start');
night(120,170,'1,950k');
text('booking 55: 4 nights',120,420,50,'start');
for(let i=0;i<4;i++)night(120+i*165,460,'450k');
text('average of the two rates',1450,170,48);
text('(1,950,000 + 450,000) / 2',1450,250,44);
text('= 1,200,000',1450,330,56);
line(1240,320,1660,305,{strokeWidth:5});
highlight(1180,690,540,90);
text('total money / total nights',1450,560,48);
text('3,750,000 / 5',1450,650,44);
text('= 750,000',1450,755,60);
arrow([[800,600],[930,700],[1140,725]],{stroke:BLUE});
text('every night counts once',520,800,46,'middle',BLUE);
text('k means thousand vnd',520,900,40,'middle',GREY);
signature();
