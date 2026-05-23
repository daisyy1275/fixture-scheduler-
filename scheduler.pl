%Statment of non-plagiarism
%i declare that all the information in this assigment
%is solely my own work (except elements that are explicitly attributed to another source)
%i acknowledge the DCU academic policy on plagiarism
%Daisy Ighedosa, student number: 26553

%setting the teams into their league
group(a_league, [team1, team2, team3, team4, team5]).
group(b_league, [team6, team7, team8, team9, team10]).
group(c_league, [team11, team12, team13, team14, team15]).
group(d_league, [team16, team17, team18, team19, team20]).
group(e_league, [team21, team22, team23, team24, team25]).
group(f_league, [team26, team27, team28, team29, team30]).


%gets list of matches per group
group_games(Group, Matches):- 
    group(Group, Teams),
    findall((X,Y), 
            (select(X, Teams, Rest), 
             member(Y, Rest), 
             X @< Y),
            Matches).
%puts every macth from each group into a big list
join_matches(EVERYmatch):- findall(M, (group(League, _), group_games(League, GroupGames),
member(M, GroupGames)), EVERYmatch).


%for every group each team has to have 2 home matches and 2 away matches. 
%this will pick weather the team is home or away

home_away(Group, Fixtures) :-
    group_games(Group, Matches), %unorded matches
    get_teams(Matches, Teams), %get the teams
    count(Teams, Counter), %creates (teamName, Homecount, AWAYcount)
    match_location(Matches, Counter, Fixtures). %assgines home or away
  
    %goes throught he matches and gets teams
    get_teams(Matches, Teams):- findall(Team, (member((X, Y), Matches), (Team= X ; Team=Y)), NewL), sort(NewL, Teams).


  %created a count tracker which will let us know how many home or away matches each team     has
    count([], []).
    count([Team|Tail], [(Team, 0, 0)|T]) :- count(Tail, T).

    
  %no matches remain
  match_location([], Counter, []):-
         check_count(Counter).
     
       %picks team1 as home and team2 as away
       %incremnts/decremnts counter using change
       match_location([(Team1, Team2)|Tail], Counter, [(Team1, Team2)|Fixtures]):-
         change(Team1, home, Counter, C1),
          change(Team2, away, C1, C2),
         match_location(Tail, C2, Fixtures).
      %Team2 as home, team1 as away
      match_location([(Team1, Team2)|Tail], Counter, [(Team2, Team1)|Fixtures]):-
          change(Team2, home, Counter, C1),
          change(Team1, away, C1, C2),
            match_location(Tail, C2, Fixtures).

    %increases home or away count for the teams making sure it doesnt go over 2
    change(Team, home, [(Team, H, A)|Tail],  [(Team, H1, A)|Tail]):-  H1 is H + 1, H1=< 2.

   change(Team, away, [(Team, H, A)|Tail],  [(Team, H, A1)|Tail]):-  A1 is A + 1, A1=< 2.
  %recursively tryinng to find right team to change
  change(Team, Type, [X|Tail], [X|NewTail]) :-
    change(Team, Type, Tail, NewTail).

 %makes sure have exactly 2 home and away
 check_count([]).
 check_count([(_,2,2)|Tail]) :-
    check_count(Tail).

%gets one home or away
one_home_away(Group, Fixtures) :-
    home_away(Group, Fixtures). 

%gets one home or away fixture from each group putting it into a list
all_leagues_h_a(Fixtures):-
    findall(GroupFix,
        (group(Group,_), once(home_away(Group, GroupFix))),
        AllGroups),
    append(AllGroups, Fixtures).


%gets all the matches a pickes wheather it should be home or away
%creates a tracker for each team

schedule(Schedule):-
   all_leagues_h_a(Fixtures),  %assigns home or away
   get_teams(Fixtures, Teams), %gets the name of the teams from fixtures
   rest_days(Teams, DayPlayed), % creates a tracker of what day a team played on
   days_chosen(Fixtures, 1, DayPlayed, Schedule). %updates what team played last
   

%keeps track of the teams and if they have played or not (team, day number)
rest_days([], []).
rest_days([Team|Tail], [(Team, 0)|T]):- rest_days(Tail, T).

%takes a current day and team and rest_days(which monitors the day played by team)

see_if_rest_needed(Team, Day, [(Team, DayPlayed)|_]):- (DayPlayed =:= 0 ; Difference is Day - DayPlayed, Difference >= 4).
see_if_rest_needed(Team, Day, [_|Tail]) :- see_if_rest_needed(Team, Day, Tail).

%if the team changes the one in the predicate it updates the day that with played with
%the new day in the predicate
change_Day(Team, Day, [(Team, _)|Tail], [(Team, Day)|Tail]).
change_Day(Team, Day, [(NotTeam, X)|Tail], [(NotTeam, X)|NTail]):- change_Day(Team, Day, Tail, NTail).



%base case
days_chosen([], _, _, []).
%schedule at most 3 matches at present, put leftovers to the coming day
days_chosen(Matches, Day, DayPlayed, Schedule) :- 
   today(Matches, [], [], Chosen, _, DayPlayed, Day, NewDayPlayed),
   Chosen \= [],
   subtract(Matches, Chosen, Rest),
   insert_day(Chosen, Day, DayFix),
   NextDay is Day + 1,
   days_chosen(Rest, NextDay, NewDayPlayed, RestSchedule),
   append(DayFix, RestSchedule, Schedule).

%if no matches can be scheduled, go onto the next day 
days_chosen(Matches, Day, DayPlayed, Schedule) :- 
   Matches \= [],
   NextDay is Day + 1,
   today(Matches, [], [], Chosen, _, DayPlayed, Day, _),
   Chosen == [],
   days_chosen(Matches, NextDay, DayPlayed, Schedule).
 



%picking at most 3 matches with different teams
today(Matches, Already_Picked, Teams, Already_Picked,  Rest, DayPlayed, _, DayPlayed):- length(Already_Picked, 3), subtract(Matches, Already_Picked, Rest).

%no matches left to pick for the present day
today([], Already_Picked, _, Already_Picked, [], DayPlayed, _, DayPlayed).



%picking a match but making sure they teams have rested beforehand or arent playign today
today([(H,A)|Tail], Already_Picked, Teams, Chosen, Rest, DayPlayed, Day, NewDayPlayed):- 
    not_in_list(H, Teams), 
    not_in_list(A, Teams),
    see_if_rest_needed(H, Day, DayPlayed),
    see_if_rest_needed(A, Day, DayPlayed),
    change_Day(H, Day, DayPlayed, Track_afterH),
    change_Day(A, Day,  Track_afterH, Track_afterA),
    append( Already_Picked, [(H,A)], NewPicked),
    append(Teams, [H,A], NewTeams),
    today(Tail, NewPicked, NewTeams, Chosen, Rest, Track_afterA, Day, NewDayPlayed).

%skip the match if the teams are unable to play the match on the present day 
today([_|Tail],   Already_Picked, Teams, Chosen, Rest, DayPlayed, Day, NewDayPlayed):- 
   today(Tail,  Already_Picked, Teams, Chosen, Rest, DayPlayed, Day, NewDayPlayed).

%help to check if the item is not in the list
not_in_list(_, []).
not_in_list(X, [Head|T]):- X \= Head, not_in_list(X, T).

%add the number of day
insert_day([], _, []).
insert_day([(H,A)|T], Day, [(H,A,Day)|Tail]) :- insert_day(T, Day, Tail).
    
   

    
        
    