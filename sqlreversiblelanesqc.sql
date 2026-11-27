SELECT *
FROM usa_reversible_lanes
LIMIT 10;

SELECT osm_id, highway
FROM usa_reversible_lanes
WHERE name = '';

SELECT highway, COUNT(*) AS total
FROM usa_reversible_lanes
GROUP BY highway
ORDER BY total DESC;

SELECT oneway, COUNT(*) AS total
FROM usa_reversible_lanes
GROUP BY oneway
ORDER BY total DESC;

SELECT osm_id,name, oneway, oneway_conditional, highway,lanes_reversible
FROM usa_reversible_lanes
where oneway='yes' AND oneway_conditional='';

select *
from usa_reversible_lanes
where oneway='yes' AND oneway_conditional='';

select *
from usa_reversible_lanes
where lanes_reversible>=lanes and lanes != '' and lanes_reversible != '';

select lanes_reversible, count(*) AS total
from usa_reversible_lanes
group by lanes_reversible
ORDER BY total DESC;

SELECT *
FROM usa_reversible_lanes
WHERE lanes_reversible='' AND oneway='reversible'
