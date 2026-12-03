import '../sections/media/image_section.dart';
import '../sections/project_section.dart';
import '../sections/text_section.dart';

/// Data Into IPL: the sections of its project page.
List<ProjectSection> dataIntoIplSections() => const [
  TextSection(
    title: 'Description',
    content: [
      SubHeading('Predictive Model for IPL Power Play Score'),
      Para(
        "The Predictive Model for IPL Power Play Score is a data-driven solution that uses "
        "scikit-learn, numpy, matplotlib's pyplot, and pandas to predict the number of runs "
        "scored by a team during the first 6 overs of an IPL match, also known as the power play. "
        "This model is a part of a research initiative at IIT Madras to analyze the data from the "
        "IPL competition since its inception in 2008. The model is designed to provide valuable "
        "insights into team performance and help cricket enthusiasts make informed predictions.",
      ),
      SubHeading('Data Sources'),
      Para('The model is built using two datasets:'),
      Numbered([
        ListItem(
          "**Ball by Ball Dataset:** This dataset contains detailed information about "
          "individual deliveries in each match, including features like innings, overs, ball "
          "number, batter, bowler, extras, runs scored, wickets, and other relevant data. The "
          "dataset is used to understand the dynamics of each delivery and its impact on the "
          "team's performance.",
        ),
        ListItem(
          '**Matches Result Dataset:** This dataset provides comprehensive match-related '
          'information, such as the city, date, season, teams competing, venue, toss details, '
          'winning team, margin of victory, and players of the match. It helps in analyzing '
          'the overall match outcomes and understanding the context of each match.',
        ),
      ]),
      SubHeading('Model Implementation'),
      Para(
        'The predictive model utilizes various machine learning techniques provided by '
        'scikit-learn to perform both classification and regression tasks:',
      ),
      Bullets([
        ListItem(
          '**Classification:** This approach assumes that the runs scored by a batsman fall '
          'in the range [0,8] and thus produces label in this range and then averages the '
          'runs that the team may score in the first 36 balls of the game.',
        ),
        ListItem(
          '**Regression:** This approach tries to calculate the average run that the batsman '
          'will score per ball, and then spans it for 36 balls.',
        ),
      ]),
      SubHeading('Data Preprocessing'),
      Para(
        "Prior to model training, the datasets are cleaned and preprocessed using pandas to "
        "handle missing values, convert categorical variables into numerical representations, and "
        "perform feature engineering to extract valuable insights from the data. The processed "
        "data is then split into training and testing sets to evaluate the model's performance "
        "accurately.",
      ),
      SubHeading('Model Evaluation and Visualization'),
      Para(
        "The predictive model is evaluated using metrics such as accuracy, mean squared error, "
        "and other relevant measures. Matplotlib's pyplot is employed to visualize the results, "
        "displaying the predicted power play scores and match outcomes, as well as comparing them "
        "with actual results to assess the model's accuracy.",
      ),
    ],
  ),
  TextSection(
    title: 'Dataset',
    content: [
      SubHeading('Dataset Descriptions', level: 4),
      Para(
        '**Ball by Ball dataset** - This dataset contains every ball bowled with bowler mapped to '
        'batter, along with details like runs scored, innings, batting team, etc.',
      ),
      Para('**Features:**'),
      Bullets([
        ListItem('**ID:** Unique identifier for each match.'),
        ListItem('**innings:** The inning number (1 or 2).'),
        ListItem('**overs:** The over number within the inning.'),
        ListItem('**ballnumber:** The ball number within the over.'),
        ListItem('**batter:** The name of the batter facing the ball.'),
        ListItem('**bowler:** The name of the bowler delivering the ball.'),
        ListItem('**non-striker:** The name of the non-striking batter.'),
        ListItem('**extra_type:** Type of extra (e.g., wide, no-ball), if any.'),
        ListItem('**batsman_run:** Runs scored by the batter off that ball.'),
        ListItem('**extras_run:** Extra runs conceded off that ball.'),
        ListItem('**total_run:** Total runs scored off that ball (batsman_run + extras_run).'),
        ListItem('**non_boundary:** Indicates if the run(s) scored were not from a boundary.'),
        ListItem('**isWicketDelivery:** Indicates if the ball resulted in a wicket.'),
        ListItem('**player_out:** Name of the player who got out, if any.'),
        ListItem('**kind:** Type of dismissal (e.g., bowled, caught).'),
        ListItem('**fielders_involved:** Names of fielders involved in the dismissal.'),
        ListItem('**BattingTeam:** The team batting in that inning.'),
      ]),
      Para(
        '**Match Result dataset** - This dataset contains the result of every match played in the '
        'IPL, who won, who lost and by what margin.',
      ),
      Para('**Features:**'),
      Bullets([
        ListItem('**ID:** Unique identifier for each match.'),
        ListItem('**City:** The city where the match was played.'),
        ListItem('**Date:** The date on which the match was played.'),
        ListItem('**Season:** The IPL season (year).'),
        ListItem('**MatchNumber:** The match number within the season.'),
        ListItem('**Team1:** The first team playing the match.'),
        ListItem('**Team2:** The second team playing the match.'),
        ListItem('**Venue:** The venue where the match was played.'),
        ListItem('**TossWinner:** The team that won the toss.'),
        ListItem('**TossDecision:** The decision made by the toss winner (bat or field).'),
        ListItem('**SuperOver:** Indicates if the match had a Super Over.'),
        ListItem('**WinningTeam:** The team that won the match.'),
        ListItem('**WonBy:** The method by which the match was won (runs or wickets).'),
        ListItem('**Margin:** The margin of victory (number of runs or wickets).'),
        ListItem('**method:** The method of result determination, if any (e.g., DLS method).'),
        ListItem('**Player_of_Match:** The player awarded the Player of the Match.'),
        ListItem('**Team1Players:** List of players in Team1.'),
        ListItem('**Team2Players:** List of players in Team2.'),
        ListItem('**Umpire1:** Name of the first umpire.'),
        ListItem('**Umpire2:** Name of the second umpire.'),
      ]),
      Para(
        '**Player dataset** - This dataset contains the details of every player who has played in '
        'the IPL, and which team do they play for.',
      ),
      Para('**Features:**'),
      Bullets([
        ListItem('**player:** Name of the player.'),
        ListItem('**Team:** The team the player is associated with.'),
      ]),
    ],
  ),
  TextSection(
    title: 'Project',
    content: [
      Para(
        'At first we started to search the data top to bottom and concluded that the team in '
        'which the player does not matter as the players change team every season depending on '
        'the auction for players, so we only focused on the player and the performance of the '
        'player in the match. We used the batter and bowler data to calculate performance of each '
        'batter and bowler in the matches. And we introduced generalization in the models to '
        'handle a batter and bowler who have never been paired in the history of IPL from 2007.',
      ),
      Para(
        'We check the histogram for the frequency of the runs scored by the batters and bowlers '
        'in the dataset.',
      ),
    ],
  ),
  ImageSection(
    asset: 'lib/assets/images/project_images/data_into_ipl/histogram.png',
    caption: 'Histogram of the frequency of the runs scored by the batters and bowlers',
    figure: 1,
    aspectRatio: 1.493,
    natural: true,
  ),
  TextSection(
    content: [
      Para(
        'We made a list of possible runs that can be scored by a batter and bowler in a delivery '
        'as [0,1,2,3,4,5,6,7]. Then we created a classifier model to predict the runs scored by a '
        'batter in a delivery and the multiply the run per delivery by 36 to get the total runs '
        'scored by the team in the power play.',
      ),
    ],
  ),
  TextSection(
    title: 'Results',
    content: [
      Para(
        "The whole competition was challenging as we had to predict scores of every match's power "
        "play scores just the day before the match. We were excitedly watching each and every "
        "match to see how our model was performing. While we were not able to win the first "
        "prize, we were able to secure first spot in one of the sub categories and secure us some "
        "merchandise.",
      ),
    ],
  ),
];
