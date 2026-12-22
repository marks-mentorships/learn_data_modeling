// size: 2000x1100
// out: images/stage8/bridge_tables/01_shared_listing.png
// Reader gets: one amount is split over three hosts by their weights, and the parts add up to it.
const box=(x,y,w,h)=>rect(x,y,w,h,{fill:'#fff',fillStyle:'solid'});
line(660,500,1250,220,{stroke:BLUE}); line(660,540,1250,540); line(660,580,1250,860);
box(100,400,560,280);
text('listing 14',380,490,60);
text('an example amount',380,565,40,'middle',GREY);
text('1,000,000 VND',380,640,52);
highlight(1270,115,620,820);
[['Quang Bui','0.5','500,000',220],['Nga Ho','0.3','300,000',540],['Duc Mai','0.2','200,000',860]].forEach(([n,w,a,y])=>{
  box(1250,y-95,600,190);text(n,1550,y-20,52);text(a+' VND',1550,y+60,52);
});
text('weight 0.5',900,320,50,'middle',BLUE);
text('weight 0.3',950,515,50);
text('weight 0.2',900,790,50);
text('0.5 + 0.3 + 0.2 = 1',640,1010,54);
signature();
