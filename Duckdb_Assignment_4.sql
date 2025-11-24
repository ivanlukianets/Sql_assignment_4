
-- To see the structure of the first JSON File
select json_structure(unnest(games))
    from read_json("steam_2025_5k-dataset-games_20250831.json",
    maximum_object_size=1073741824);
-- {"appid":"UBIGINT","name_from_applist":"VARCHAR",
-- "app_details":{"appid":"UBIGINT","success":"BOOLEAN","fetched_at":"VARCHAR",
-- "data":{"type":"VARCHAR","name":"VARCHAR","steam_appid":"UBIGINT","required_age":"UBIGINT",
-- "is_free":"BOOLEAN","detailed_description":"VARCHAR","about_the_game":"VARCHAR","short_description":"VARCHAR",
-- "fullgame":{"appid":"VARCHAR","name":"VARCHAR"},"header_image":"VARCHAR","capsule_image":"VARCHAR",
-- "capsule_imagev5":"VARCHAR","website":"NULL","pc_requirements":{"minimum":"VARCHAR","recommended":"VARCHAR"},
-- "mac_requirements":{"minimum":"VARCHAR","recommended":"VARCHAR"},"linux_requirements":{"minimum":"VARCHAR","recommended":"VARCHAR"},
-- "developers":["VARCHAR"],"publishers":["VARCHAR"],"package_groups":["NULL"],"platforms":{"windows":"BOOLEAN","mac":"BOOLEAN","linux":"BOOLEAN"},
-- "categories":[{"id":"UBIGINT","description":"VARCHAR"}],"release_date":{"coming_soon":"BOOLEAN","date":"VARCHAR"},
-- "support_info":{"url":"VARCHAR","email":"VARCHAR"},"background":"VARCHAR","background_raw":"VARCHAR",
-- "content_descriptors":{"ids":["NULL"],"notes":"NULL"},"ratings":{"dejus":{"rating_generated":"VARCHAR","rating":"VARCHAR",
-- "required_age":"VARCHAR","banned":"VARCHAR","use_age_gate":"VARCHAR","descriptors":"VARCHAR"},"steam_germany":{"rating_generated":"VARCHAR",
-- "rating":"VARCHAR","required_age":"VARCHAR","banned":"VARCHAR","use_age_gate":"VARCHAR","descriptors":"VARCHAR"},"esrb":"NULL","pegi":"NULL",
-- "usk":"NULL","oflc":"NULL","crl":"NULL","nzoflc":"NULL","cero":"NULL","kgrb":"NULL","csrr":"NULL","bbfc":"NULL","fpb":"NULL","video":"NULL",
-- "mda":"NULL","agcom":"NULL","cadpa":"NULL"},"controller_support":"NULL","supported_languages":"NULL","genres":"NULL","screenshots":"NULL",
-- "movies":"NULL","legal_notice":"NULL","price_overview":"NULL","packages":"NULL","achievements":"NULL","reviews":"NULL","drm_notice":"NULL",
-- "dlc":"NULL","recommendations":"NULL","demos":"NULL","metacritic":"NULL","ext_user_account_notice":"NULL"}}}


create or replace table games_by_category as
WITH prepared_cte as(
    SELECT  unnest( games) as games
    FROM read_json("steam_2025_5k-dataset-games_20250831.json",
    maximum_object_size=1073741824)
    )

    SELECT
    games.appid,
    games.name_from_applist,



    games.app_details.fetched_at,

    games.app_details.data.type,



    games.app_details.data.is_free,
    games.app_details.data.header_image,

    games.app_details.data.developers,
    games.app_details.data.publishers,

    games.app_details.data.platforms.windows,
    games.app_details.data.platforms.mac,
    games.app_details.data.platforms.linux,

    unnest(games.app_details.data.categories).id  as category_id,
    unnest(games.app_details.data.categories).description  as category_description,


    games.app_details.data.release_date.coming_soon,
    games.app_details.data.release_date.date,


    games.app_details.data.ratings.dejus.required_age,
    games.app_details.data.ratings.dejus.banned,




    games.app_details.data.ratings.steam_germany.required_age,
    games.app_details.data.ratings.steam_germany.banned,
    games.app_details.data.controller_support,
    games.app_details.data.supported_languages,
    games.app_details.data.price_overview.currency,
    ifnull(cast( REGEXP_EXTRACT(games.app_details.data.price_overview.final_formatted, '[+-]?[0-9]+(\.[0-9]+)?') as decimal),0) as price,
    games.app_details.data.packages,
    games.app_details.data.achievements.total as total_achievements,
    games.app_details.data.metacritic.score as metacritic_score
    from prepared_cte;


create or replace table games_by_genres as
WITH prepared_cte as(
    SELECT  unnest( games) as games
    FROM read_json("steam_2025_5k-dataset-games_20250831.json",
    maximum_object_size=1073741824)
    )

    SELECT
    games.appid,
    games.name_from_applist,



    games.app_details.fetched_at,

    games.app_details.data.type,



    games.app_details.data.is_free,
    games.app_details.data.header_image,

    games.app_details.data.developers,
    games.app_details.data.publishers,

    games.app_details.data.platforms.windows,
    games.app_details.data.platforms.mac,
    games.app_details.data.platforms.linux,

    unnest(games.app_details.data.genres).id  as genre_id,
    unnest(games.app_details.data.genres).description  as genre_description,


    games.app_details.data.release_date.coming_soon,
    games.app_details.data.release_date.date,
    nullif(left( right(REGEXP_EXTRACT(games.app_details.data.release_date.date,',\s*(.*)$'),5),4),'') as year,

    games.app_details.data.ratings.dejus.required_age,
    games.app_details.data.ratings.dejus.banned,




    games.app_details.data.ratings.steam_germany.required_age,
    games.app_details.data.ratings.steam_germany.banned,
    games.app_details.data.controller_support,
    games.app_details.data.supported_languages,

    games.app_details.data.price_overview.currency,
    ifnull(cast( REGEXP_EXTRACT(games.app_details.data.price_overview.final_formatted, '[+-]?[0-9]+(\.[0-9]+)?') as decimal),0) as price,
    games.app_details.data.achievements.total as total_achievements,
    games.app_details.data.metacritic.score as metacritic_score
    from prepared_cte;

create or replace table just_games as
WITH prepared_cte as(
    SELECT to_json( unnest( games)) as games
    FROM read_json("steam_2025_5k-dataset-games_20250831.json",
    maximum_object_size=1073741824)
    )

    SELECT
    games.appid,
    games.name_from_applist,

    games.app_details.fetched_at,

    games.app_details.data.type,



    games.app_details.data.is_free,
    games.app_details.data.header_image,

    games.app_details.data.developers[0] as developers,
    games.app_details.data.publishers[0] as publishers,

    games.app_details.data.platforms.windows,
    games.app_details.data.platforms.mac,
    games.app_details.data.platforms.linux,

    games.app_details.data.release_date.coming_soon,
    games.app_details.data.release_date.date,
    nullif(left( right(REGEXP_EXTRACT(games.app_details.data.release_date.date,',\s*(.*)$'),5),4),'') as year,


    games.app_details.data.ratings.dejus.required_age,
    games.app_details.data.ratings.dejus.banned,




    games.app_details.data.ratings.steam_germany.required_age,
    games.app_details.data.ratings.steam_germany.banned,
    games.app_details.data.controller_support,
    games.app_details.data.price_overview.currency,
    ifnull(cast( REGEXP_EXTRACT(games.app_details.data.price_overview.final_formatted, '[+-]?[0-9]+(\.[0-9]+)?') as decimal),0) as price,
    games.app_details.data.packages,
    games.app_details.data.achievements.total as total_achievements,
    games.app_details.data.metacritic.score as metacritic_score,
    games.app_details.data.reviews
    from prepared_cte;


-- Insight 1: Top 10 publishers by number of games and there average price
-- top 1 is "KOMODO" bunch of oriental games with medium price of 15.7 $
-- Most publishers have prices under 20 $
select publishers,avg(price) as avg_price, count(*) as number_of_games
from just_games
where publishers is not null
and price is not null
and contains(currency,'USD' )
group by publishers
order by  number_of_games desc
limit 10;


-- Number of developers which self-published and those who used external publisher
-- 72 % are self-published and 28 % used external publisher
select countif(developers = publishers) as dev_is_pub, countif(developers != publishers) as dev_is_not_pub
from just_games;

-- Distribution of released or coming soon games by year
-- Most of published games are during 2016-2025
select year , count(*) as number_of_games
from just_games
where year is not null
group by year
order by number_of_games desc;

-- Genres by average price of the game
-- The most expensive is Animation and Modeling and Design and Illustration
-- The cheepest(that not completely free) is violent, gore, casual, indie
with genres as (
    select distinct genre_id, string_agg(distinct genre_description, ', ') as genres
from games_by_genres
GROUP BY genre_id
order by genre_id
),
 avg_genres as (
    select  genre_id ,  avg(price) as avg_price
    from games_by_genres
    group by  genre_id
)
select g.genres, a.avg_price
    from genres g
    join avg_genres a
    on a.genre_id = g.genre_id
    order by avg_price desc ;


-- Rate of window's, mac's, linux's support grouped by categories
-- In most categories mac's and linux's percentage is lower than 30%
-- One category with almost 100 % everywhere is Additional High-Quality Audio
with categories_support as (
    select category_id, (countif(windows = true)/ count(*)) * 100 as windows_support_pecentage,
       (countif(mac = true)/ count(*)) * 100 as mac_support_pecentage,
       (countif(linux = true)/ count(*)) * 100 as linux_support_pecentage
    from games_by_category
    group by category_id
),
categories_list as(
    select category_id, string_agg(distinct category_description,', ') as categories
    from games_by_category
    group by category_id
)
select l.category_id, l.categories, s.windows_support_pecentage, s.mac_support_pecentage, s.linux_support_pecentage
from categories_support s
join categories_list l
on s.category_id = l.category_id;