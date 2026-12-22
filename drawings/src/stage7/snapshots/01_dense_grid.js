// size: 2000x1200
// out: images/stage7/snapshots/01_dense_grid.png
// Reader gets: every listing has a cell in every month, and only nights add up across months.
const box=(x,y,w,h)=>rect(x,y,w,h,{fill:'#fff',fillStyle:'solid'});
['jan 2020','feb 2020','mar 2020'].forEach((m,i)=>text(m,650+i*460,90,50));
const rows=[['listing 8',[18,6,17],[2,5,11]],['listing 12',[2,5,0],[1,3,3]],['listing 23',[0,0,0],[0,0,0]]];
rows.forEach(([name,n,r],j)=>{const y=130+j*190;text(name,330,y+100,50,'end');
  n.forEach((v,i)=>{const x=430+i*460;box(x,y,440,170);
    if(j===1&&i===2)highlight(x+25,y+18,390,62);
    text('nights '+v,x+220,y+68,46);text('reviews to date '+r[i],x+220,y+136,42,'middle',GREY);});});
text('listing 8, across the months:',90,790,46,'start');
text('nights  18 + 6 + 17 = 41',90,900,52,'start');
curve([[900,885],[925,915],[985,840]],{strokeWidth:6});
text('reviews  2 + 5 + 11 = 18',90,1040,52,'start');
line(910,995,975,1060,{strokeWidth:6});line(975,995,910,1060,{strokeWidth:6});
arrow([[1050,1025],[1150,1005],[1250,1025]],{stroke:BLUE});
text('take march only: 11',1290,1040,52,'start',BLUE);
signature();
