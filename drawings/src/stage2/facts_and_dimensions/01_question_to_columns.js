// size: 2000x1100
// out: images/stage2/facts_and_dimensions/01_question_to_columns.png
// Reader gets: the word you sum is a measure in the fact, the words after "by" and "for" are attributes in a dimension.
const solid={fill:'#fff',fillStyle:'solid'};
highlight(330,85,290,85);
text('revenue',475,150,72); text('by',700,150,72); text('city',890,150,72); text('for',1100,150,72); text('entire homes',1470,150,72);
arrow([[475,190],[430,370],[475,560]],{stroke:BLUE});
arrow([[890,190],[1100,400],[1275,580]]);
arrow([[1520,190],[1600,390],[1580,580]]);
text('sum it',360,340,46,'end'); text('group by it',950,340,46,'end'); text('filter on it',1630,340,46,'start');
// fact
rect(170,600,610,330,solid); text('fct_bookings',475,665,54); text('fact table',475,720,38,'middle',GREY);
line(200,745,750,745,{strokeWidth:2});
text('amount_vnd',475,810,48); text('1,500,000',475,880,44);
// dimension
rect(1030,600,800,330,solid); text('dim_listing',1430,665,54); text('dimension',1430,720,38,'middle',GREY);
line(1060,745,1800,745,{strokeWidth:2});
text('city_name',1250,810,48); text('room_type',1600,810,48); text('Hanoi',1250,880,44); text('entire home',1600,880,44);
curve([[780,760],[900,775],[1030,760]]); text('listing_id',905,830,38);
text('measure',475,995,52); text('attributes',1430,995,52);
signature();
