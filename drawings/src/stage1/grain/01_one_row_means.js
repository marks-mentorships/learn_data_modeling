// size: 2000x1000
// out: images/stage1/grain/01_one_row_means.png
// Reader gets: in each of three tables, one row stands for a different thing.
const table=(x,y,w,name,head,rows,hit,label)=>{
  const cw=w/head.length, rh=80;
  text(name,x+w/2,y-30,48);
  if(label==='one listing + one host') highlight(x+6,y+rh*(hit+1)+8,w-12,rh-14);
  rect(x,y,w,rh*(rows.length+1),{fill:'none'});
  line(x,y+rh,x+w,y+rh);
  head.forEach((h,i)=>text(h,x+cw*i+cw/2,y+52,34,'middle',GREY));
  rows.forEach((r,j)=>r.forEach((v,i)=>text(v,x+cw*i+cw/2,y+rh*(j+1)+52,38)));
  ell(x+w/2,y+rh*(hit+1)+rh/2,w+44,rh+6,{strokeWidth:2.8});
  arrow([[x+w/2,y+rh*5+50],[x+w/2-12,y+rh*5],[x+w/2,y+rh*4+28]],{stroke:label==='one listing + one host'?BLUE:INK});
  text(label,x+w/2,y+rh*5+105,44);
};
table(80,170,500,'bookings',['id','user_id','nights'],[['42','21','5'],['43','12','5'],['44','5','1']],1,'one booking');
table(750,170,520,'listing_hosts',['listing_id','host_id','share_pct'],[['3','3','100'],['4','2','60'],['4','5','40']],1,'one listing + one host');
table(1440,170,480,'listing_changes',['listing_id','changed_on'],[['1','2019-10-22'],['2','2019-10-09'],['2','2020-02-10']],2,'one change to one listing');
signature();
