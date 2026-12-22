## Hint 1

The first table is done. For the second, the question about a listing is yes or no: does it have at least one of the two?

## Hint 2

Leave the bridge out of the `FROM` clause, so no booking can repeat. Test it in `WHERE` with `EXISTS` or `IN`.

## Hint 3

`... WHERE f.state = 'checked_out' AND h.listing_id IN (SELECT x.listing_id FROM app.listing_amenities x JOIN app.amenities a ON a.id = x.amenity_id WHERE a.amenity_name IN ('wifi', 'pool'))`.
