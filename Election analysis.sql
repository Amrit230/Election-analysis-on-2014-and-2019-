select * from  constituency_wise_results_2014;
select * from constituency_wise_results_2014
where category="NA";
select count(pc_name)  from constituency_wise_results_2014;
# list  top 5 /bottom 5 consituency of 2014 and 2019 in terms of voter turn out  ratio
# list top 5 consituency on the basis voter turn out 2014  ratio
select  
		pc_name,
        sum(postal_votes+ total_votes) as  Total_votes,
		Max(total_electors) as total_electro,
         Round(( sum(postal_votes+ total_votes) /max(total_electors)) * 100,1) as  voter_turn_out
        from constituency_wise_results_2014
        group by pc_name
        order by voter_turn_out Desc
        limit 5;
        
# list of bottom  5  consiturncy   on the basi of voters turn oUt in 2014
select  
		pc_name,
        sum(postal_votes+ total_votes) as  Total_votes,
		Max(total_electors) as total_electro,
         Round(( sum(postal_votes+ total_votes) /max(total_electors)) * 100,1) as  voter_turn_out
        from constituency_wise_results_2014
        group by pc_name
        order by voter_turn_out Asc
        limit 5;
# list of top	5  consiturncy   on the basi of voters turn oUt in 2019
select  
		pc_name,
        sum(postal_votes+ total_votes) as  Total_votes,
		Max(total_electors) as total_electro,
         Round(( sum(postal_votes+ total_votes) /max(total_electors)) * 100,1) as  voter_turn_out
        from constituency_wise_results_2019
        group by pc_name
        order by voter_turn_out Desc
        limit 5;
	# list of bottom	5 consiturncy   on the basi of voters turn oUt in 2019
    select  
		pc_name,
        sum(postal_votes+ total_votes) as  Total_votes,
		Max(total_electors) as total_electro,
         Round(( sum(postal_votes+ total_votes) /max(total_electors)) * 100,1) as  voter_turn_out
        from constituency_wise_results_2019
        group by pc_name
        order by voter_turn_out asc
        limit 5;
# list  top 5 /bottom 5  state of 2014 and 2019 in terms of voter turn out  ratio



# list  top 5  state of 2014 in terms of voter turn out  ratio
select * from constituency_wise_results_2014;
select  
		state,
        sum(postal_votes+ total_votes) as  Total_votes,
		Max(total_electors) as total_electro,
         Round(( sum(postal_votes+ total_votes) /max(total_electors)) * 100,1) as  voter_turn_out
        from constituency_wise_results_2014
        group by state
        order by voter_turn_out  desc
        limit 5;
# list   bottom	5  state of 2014 in terms of voter turn out  ratio
select  
		state,
        sum(postal_votes+ total_votes) as  Total_votes,
		Max(total_electors) as total_electro,
         Round(( sum(postal_votes+ total_votes) /max(total_electors)) * 100,1) as  voter_turn_out
        from constituency_wise_results_2014
        group by state
        order by voter_turn_out  Asc
        limit 5;
        
# list  toP	5  state of 2014	in terms of voter turn out  ratio
select  
		state,
        sum(postal_votes+ total_votes) as  Total_votes,
		Max(total_electors) as total_electro,
         Round(( sum(postal_votes+ total_votes) /max(total_electors)) * 100,1) as  voter_turn_out
        from constituency_wise_results_2019
        group by state
        order by voter_turn_out  desc
        limit 5;
# list  Bottom	 state of 2019	in terms of voter turn out  ratio
select  
		state,
        sum(postal_votes+ total_votes) as  Total_votes,
		Max(total_electors) as total_electro,
         Round(( sum(postal_votes+ total_votes) /max(total_electors)) * 100,1) as  voter_turn_out
        from constituency_wise_results_2019
        group by state
        order by voter_turn_out  Asc
        limit 5;
        
# which consitituencies  have elected the same party  for two consecutive  elections rank  them by % of votes  to wining  party in  2019
select * from  constituency_wise_results_2019;
select * from  constituency_wise_results_2014;
ALTER TABLE table_name
ADD COLUMN column_name data_type
ALTER TABLE constituency_wise_results_2014
ADD COLUMN year INT DEFAULT 2014;
ALTER TABLE constituency_wise_results_2019
ADD COLUMN year INT DEFAULT 2019;
select  * from constituency_wise_results_2019;
select * from constituency_wise_results_2014;

-- Step 1: Find the winning party per constituency in 2014
WITH Winner2014 AS (
  SELECT 
    state,
    pc_name,
    party,
    SUM(total_votes) AS party_votes_2014
  FROM constituency_wise_results_2014
  GROUP BY state, pc_name, party
),
MaxVotes2014 AS (
  SELECT 
    state,
    pc_name,
    MAX(party_votes_2014) AS max_votes_2014
  FROM Winner2014
  GROUP BY state, pc_name
),
WinningParties2014 AS (
  SELECT w14.state, w14.pc_name, w14.party, w14.party_votes_2014
  FROM Winner2014 w14
  JOIN MaxVotes2014 mv14 
    ON w14.state = mv14.state 
   AND w14.pc_name = mv14.pc_name
   AND w14.party_votes_2014 = mv14.max_votes_2014
),

-- Step 2: Find the winning party per constituency in 2019
Winner2019 AS (
  SELECT 
    state,
    pc_name,
    party,
    SUM(total_votes) AS party_votes_2019
  FROM constituency_wise_results_2019
  GROUP BY state, pc_name, party
),
MaxVotes2019 AS (
  SELECT 
    state,
    pc_name,
    MAX(party_votes_2019) AS max_votes_2019
  FROM Winner2019
  GROUP BY state, pc_name
),
WinningParties2019 AS (
  SELECT w19.state, w19.pc_name, w19.party, w19.party_votes_2019
  FROM Winner2019 w19
  JOIN MaxVotes2019 mv19 
    ON w19.state = mv19.state 
   AND w19.pc_name = mv19.pc_name
   AND w19.party_votes_2019 = mv19.max_votes_2019
),

-- Step 3: Get total votes per constituency in 2019 for vote percentage calculation
TotalVotes2019 AS (
  SELECT 
    state,
    pc_name,
    SUM(total_votes) AS total_votes_2019
  FROM constituency_wise_results_2019
  GROUP BY state, pc_name
)

-- Step 4: Select constituencies where the same party won in 2014 and 2019 and calculate vote % in 2019,
-- then rank by vote percentage descending
SELECT
  w19.state,
  w19.pc_name,
  w19.party AS winning_party,
  (w19.party_votes_2019 * 100.0) / tv.total_votes_2019 AS vote_percentage_2019
FROM WinningParties2014 w14
JOIN WinningParties2019 w19 
  ON w14.state = w19.state 
 AND w14.pc_name = w19.pc_name
 AND w14.party = w19.party
JOIN TotalVotes2019 tv
  ON w19.state = tv.state 
 AND w19.pc_name = tv.pc_name
ORDER BY vote_percentage_2019 DESC;

# top 5 candidates based on margin diffrence  with runners in 2014 and 2019
select  * from constituency_wise_results_2014;
select * from constituency_wise_results_2019;
#for 2014:
WITH Winner_2014 AS (
    SELECT 
        candidate,
        state,
        pc_name,
        party,
        SUM(total_votes) AS party_votes_2014,
        ROW_NUMBER() OVER (
             PARTITION BY state, pc_name 
             ORDER BY SUM(total_votes) DESC
        ) AS rn
    FROM constituency_wise_results_2014
    GROUP BY candidate, state, pc_name, party
),

top2 AS (
    SELECT 
        w.state,
        w.pc_name,
        w.party as winner_party,
        r.party as runner_party,
        w.candidate AS Winner,
        w.party_votes_2014 AS Winner_votes,
        r.candidate AS Runner,
        r.party_votes_2014 AS Runner_votes,
        (w.party_votes_2014 - r.party_votes_2014) AS margin
    FROM Winner_2014 w
    JOIN Winner_2014 r 
        ON w.state = r.state 
        AND w.pc_name = r.pc_name 
        AND w.rn = 1 AND r.rn = 2
)

SELECT 
    state,
    pc_name,
    Winner,
    winner_party,
    Runner,
    runner_party,
    Winner_votes,
    Runner_votes,
    margin
FROM top2
ORDER BY margin ASC
LIMIT 5;
# for 2019  
WITH Winner_2019 AS (
    SELECT 
        candidate,
        state,
        pc_name,
        party,
        SUM(total_votes) AS party_votes_2019,
        ROW_NUMBER() OVER (
             PARTITION BY state, pc_name 
             ORDER BY SUM(total_votes) DESC
        ) AS rn
    FROM constituency_wise_results_2019
    GROUP BY candidate, state, pc_name, party
),

top2 AS (
    SELECT 
        w.state,
        w.pc_name,
        w.party as winner_party,
        r.party as runner_party,
        w.candidate AS Winner,
        w.party_votes_2019 AS Winner_votes,
        r.candidate AS Runner,
        r.party_votes_2019 AS Runner_votes,
        (w.party_votes_2019 - r.party_votes_2019) AS margin
    FROM Winner_2019 w
    JOIN Winner_2019 r 
        ON w.state = r.state 
        AND w.pc_name = r.pc_name 
        AND w.rn = 1 AND r.rn = 2
)

SELECT 
    state,
    pc_name,
    Winner,
    winner_party,
    Runner,
    runner_party,
    Winner_votes,
    Runner_votes,
    margin
FROM top2
ORDER BY margin ASC
LIMIT 5;
#% split of votes  parties betwween  2014 vs 2019 at national level
select * from  constituency_wise_results_2014;
WITH votes_2014 AS (
    SELECT 
        party,
        SUM(total_votes) AS votes_2014
    FROM constituency_wise_results_2014
    GROUP BY party
),
votes_2019 AS (
    SELECT 
        party,
        SUM(total_votes) AS votes_2019
    FROM constituency_wise_results_2019
    GROUP BY party
),
total_2014 AS (
    SELECT SUM(total_votes) AS national_votes_2014
    FROM constituency_wise_results_2014
),
total_2019 AS (
    SELECT SUM(total_votes) AS national_votes_2019
    FROM constituency_wise_results_2019
),
all_parties AS (
    SELECT party FROM votes_2014
    UNION
    SELECT party FROM votes_2019
)
SELECT 
    ap.party,
    ROUND(COALESCE(v14.votes_2014 / t14.national_votes_2014 * 100, 0), 2) AS vote_share_2014_NATIONALLEVEL,
    ROUND(COALESCE(v19.votes_2019 / t19.national_votes_2019 * 100, 0), 2) AS vote_share_2019_NATIONALLEVEL
FROM all_parties ap
LEFT JOIN votes_2014 v14 ON ap.party = v14.party
LEFT JOIN votes_2019 v19 ON ap.party = v19.party
CROSS JOIN total_2014 t14
CROSS JOIN total_2019 t19
ORDER BY vote_share_2019_NATIONALLEVEL DESC;
#% split of votes  parties betwween  2014 vs 2019 at state  level

select * from constituency_wise_results_2014;
WITH votes_2014 AS (
    SELECT 
        state,
        party,
        SUM(total_votes) AS votes_2014
    FROM constituency_wise_results_2014
    GROUP BY state, party
),
votes_2019 AS (
    SELECT 
        state,
        party,
        SUM(total_votes) AS votes_2019
    FROM constituency_wise_results_2019
    GROUP BY state, party
),
total_2014 AS (
    SELECT 
        state,
        SUM(total_votes) AS state_votes_2014
    FROM constituency_wise_results_2014
    GROUP BY state
),
total_2019 AS (
    SELECT 
        state,
        SUM(total_votes) AS state_votes_2019
    FROM constituency_wise_results_2019
    GROUP BY state
),
all_parties_per_state AS (
    SELECT DISTINCT state, party FROM votes_2014
    UNION
    SELECT DISTINCT state, party FROM votes_2019
)
SELECT 
    aps.state,
    aps.party,
    ROUND(COALESCE(v14.votes_2014 / t14.state_votes_2014 * 100, 0), 2) AS vote_share_2014_STATELEVEL,
    ROUND(COALESCE(v19.votes_2019 / t19.state_votes_2019 * 100, 0), 2) AS vote_share_2019_STATELEVEL
FROM all_parties_per_state aps
LEFT JOIN votes_2014 v14 ON aps.state = v14.state AND aps.party = v14.party
LEFT JOIN votes_2019 v19 ON aps.state = v19.state AND aps.party = v19.party
LEFT JOIN total_2014 t14 ON aps.state = t14.state
LEFT JOIN total_2019 t19 ON aps.state = t19.state
ORDER BY state, vote_share_2019_STATELEVEL DESC;

#list  top  5 consitituencies  for two major  national parties  where they have  gained the votes 
#share  in 2019 to  as compared to 2014
select * from constituency_wise_results_2014;
select  * from constituency_wise_results_2019;

WITH votes_2014 AS (
    SELECT 
        pc_name,
        party,
        SUM(total_votes) AS votes_2014
    FROM constituency_wise_results_2014
    GROUP BY pc_name, party
),
votes_2019 AS (
    SELECT 
        pc_name,
        party,
        SUM(total_votes) AS votes_2019
    FROM constituency_wise_results_2019
    GROUP BY pc_name, party
),
total_2014 AS (
    SELECT 
        pc_name,
        SUM(total_votes) AS state_votes_2014
    FROM constituency_wise_results_2014
    GROUP BY  pc_name
),
total_2019 AS (
    SELECT 
        pc_name,
        SUM(total_votes) AS state_votes_2019
    FROM constituency_wise_results_2019
    GROUP BY pc_name
),
all_parties_per_state AS (
    SELECT DISTINCT pc_name, party FROM votes_2014
    UNION
    SELECT DISTINCT pc_name, party FROM votes_2019
) ,
combine as (
SELECT 
    aps.pc_name,
    aps.party,
    ROUND(COALESCE(v14.votes_2014 / t14.state_votes_2014 * 100, 0), 2) AS share_2014,
    ROUND(COALESCE(v19.votes_2019 / t19.state_votes_2019 * 100, 0), 2) AS share_2019
FROM all_parties_per_state aps
LEFT JOIN votes_2014 v14 ON aps.pc_name = v14.pc_name AND aps.party = v14.party
LEFT JOIN votes_2019 v19 ON aps.pc_name = v19.pc_name AND aps.party = v19.party
LEFT JOIN total_2014 t14 ON aps.pc_name = t14.pc_name
LEFT JOIN total_2019 t19 ON aps.pc_name = t19.pc_name
where  aps.party IN ('BJP', 'INC')
ORDER BY pc_name
),
gain_calc AS (
    SELECT 
        pc_name,
        party,
        share_2014,
        share_2019,
        ROUND(share_2019 - share_2014, 2) AS gain
    FROM  combine
    WHERE share_2019 - share_2014 > 0
)
SELECT *
FROM gain_calc
ORDER BY gain DESC
LIMIT 5;

#list  top  5 consitituencies  for two major  national parties  where they have lost the votes 
#share  in 2019 to  as compared to 2014
WITH votes_2014 AS (
    SELECT 
        pc_name,
        party,
        SUM(total_votes) AS votes_2014
    FROM constituency_wise_results_2014
    GROUP BY pc_name, party
),
votes_2019 AS (
    SELECT 
        pc_name,
        party,
        SUM(total_votes) AS votes_2019
    FROM constituency_wise_results_2019
    GROUP BY pc_name, party
),
total_2014 AS (
    SELECT 
        pc_name,
        SUM(total_votes) AS state_votes_2014
    FROM constituency_wise_results_2014
    GROUP BY  pc_name
),
total_2019 AS (
    SELECT 
        pc_name,
        SUM(total_votes) AS state_votes_2019
    FROM constituency_wise_results_2019
    GROUP BY pc_name
),
all_parties_per_state AS (
    SELECT DISTINCT pc_name, party FROM votes_2014
    UNION
    SELECT DISTINCT pc_name, party FROM votes_2019
) ,
combine as (
SELECT 
    aps.pc_name,
    aps.party,
    ROUND(COALESCE(v14.votes_2014 / t14.state_votes_2014 * 100, 0), 2) AS share_2014,
    ROUND(COALESCE(v19.votes_2019 / t19.state_votes_2019 * 100, 0), 2) AS share_2019
FROM all_parties_per_state aps
LEFT JOIN votes_2014 v14 ON aps.pc_name = v14.pc_name AND aps.party = v14.party
LEFT JOIN votes_2019 v19 ON aps.pc_name = v19.pc_name AND aps.party = v19.party
LEFT JOIN total_2014 t14 ON aps.pc_name = t14.pc_name
LEFT JOIN total_2019 t19 ON aps.pc_name = t19.pc_name
where  aps.party IN ('BJP', 'INC')
ORDER BY pc_name
),
loss_calc AS (
    SELECT 
        pc_name,
        party,
        share_2014,
        share_2019,
        ROUND(share_2014 - share_2019, 2) AS Loss
    FROM  combine
     WHERE share_2014 > share_2019 
)
SELECT *
FROM loss_calc
ORDER BY loss DESC
LIMIT 5;
# which consituency has voted the most in nota

# for 2014
select * from constituency_wise_results_2014;
select 
		pc_name,
        sum(total_votes) as Voted,
        party 
        FROM  constituency_wise_results_2014
        WHERE party='NOTA'
        group by  pc_name
        order by voted desc;
#for 2019  
select 
		pc_name,
        sum(total_votes) as Voted,
        party 
        FROM  constituency_wise_results_2019
        WHERE party='NOTA'
        group by  pc_name
        order by voted desc;
# which consitituency has elected  candidates whose party  has less  then 10% votes  share  at stae level  2019?
select * from constituency_wise_results_2014;

with votes_2019 as (
    SELECT 
        party,
        SUM(total_votes) AS votes_2019
    FROM constituency_wise_results_2019
    GROUP BY party
),
total_2019 AS (
    SELECT SUM(total_votes) AS national_votes_2019
    FROM constituency_wise_results_2019
)

SELECT 
    party,
	ROUND(COALESCE(votes_2019 / (select  national_votes_2019  from total_2019) * 100, 0), 2) AS vote_share_2019
    from votes_2019
    HAVING vote_share_2019 < 10;
    
    