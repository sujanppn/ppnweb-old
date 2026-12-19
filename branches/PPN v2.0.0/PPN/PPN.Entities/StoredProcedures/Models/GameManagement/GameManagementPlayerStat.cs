using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using Newtonsoft.Json;

namespace PPN.Entities.StoredProcedures.Models.GameManagement
{
    public class GameManagementPlayerStat
    {
    }



    public class GameRosterPlayerGameStatGetInputModel
    {
        [StoredProcAttributes.Name("GameRosterId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 GameRosterId { get; set; }

        [StoredProcAttributes.Name("PlayerId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerId { get; set; }

        /* 
         * Commented out for now as we don't use this parameter to get data. We use GameRosterId and PlayerId 
         * for getting data of both baseball and softball
        
        [StoredProcAttributes.Name("BaseballPlayerStatId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int BaseballPlayerStatId { get; set; }

        */

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }



    }


    public class GameRosterPlayerSoccerGameStatGetInputModel
    {
        [StoredProcAttributes.Name("GameRosterId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 GameRosterId { get; set; }

        [StoredProcAttributes.Name("PlayerId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerId { get; set; }

        [StoredProcAttributes.Name("SoccerPlayerStatId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SoccerPlayerStatId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }



    }

    public class GameRosterPlayerStatInputModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("BaseballPlayerStatId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int BaseballPlayerStatId { get; set; }

        [StoredProcAttributes.Name("GameRosterId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 GameRosterId { get; set; }

        [StoredProcAttributes.Name("PlayerId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerId { get; set; }


        [StoredProcAttributes.Name("AtBat")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? AtBat { get; set; }

        [StoredProcAttributes.Name("BatHits")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? BatHits { get; set; }

        [StoredProcAttributes.Name("QABs")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? QABs { get; set; }

        //[StoredProcAttributes.Name("Average")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        //public decimal? Average { get; set; }

        [StoredProcAttributes.Name("PitchCount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PitchCount { get; set; }

        [StoredProcAttributes.Name("PitchHits")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PitchHits { get; set; }

        [StoredProcAttributes.Name("BB")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? BB { get; set; }

        [StoredProcAttributes.Name("K")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? K { get; set; }

        [StoredProcAttributes.Name("Runs")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? Runs { get; set; }

        [StoredProcAttributes.Name("Innings")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? Innings { get; set; }

        [StoredProcAttributes.Name("Errors")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? Errors { get; set; }

        [StoredProcAttributes.Name("Assists")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? Assists { get; set; }

        [StoredProcAttributes.Name("TotalChances")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? TotalChances { get; set; }



        [StoredProcAttributes.Name("Comments")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Comments { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }
    }

    public class SoftballGameRosterPlayerStatInputModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("SoftballPlayerStatId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SoftballPlayerStatId { get; set; }


        [StoredProcAttributes.Name("GameRosterId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 GameRosterId { get; set; }

        [StoredProcAttributes.Name("PlayerId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerId { get; set; }


        [StoredProcAttributes.Name("AtBat")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? AtBat { get; set; }

        [StoredProcAttributes.Name("BatHits")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? BatHits { get; set; }

        [StoredProcAttributes.Name("QABs")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? QABs { get; set; }

        //[StoredProcAttributes.Name("Average")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        //public decimal? Average { get; set; }

        [StoredProcAttributes.Name("PitchCount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PitchCount { get; set; }

        [StoredProcAttributes.Name("PitchHits")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PitchHits { get; set; }

        [StoredProcAttributes.Name("BB")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? BB { get; set; }

        [StoredProcAttributes.Name("K")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? K { get; set; }

        [StoredProcAttributes.Name("Runs")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? Runs { get; set; }

        [StoredProcAttributes.Name("Innings")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? Innings { get; set; }

        [StoredProcAttributes.Name("Errors")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? Errors { get; set; }

        [StoredProcAttributes.Name("Assists")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? Assists { get; set; }

        [StoredProcAttributes.Name("TotalChances")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? TotalChances { get; set; }



        [StoredProcAttributes.Name("Comments")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Comments { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }
    }

    public class GmBaseballPlayerStatReportByTeamModel
    {

        public int SeasonTeamId { get; set; }
        public string TeamName { get; set; }
        public string RosterName { get; set; }
        public string OpponentTeamName { get; set; }
        public int? AtBat { get; set; }
        public int? BatHits { get; set; }
        public int? QABs { get; set; }
        public string Average { get; set; }
        public int? PitchCount { get; set; }
        public int? PitchHits { get; set; }
        public int? BB { get; set; }
        public int? K { get; set; }
        public int? Runs { get; set; }
        public decimal? Innings { get; set; }
        public int? Errors { get; set; }
        public int? Assists { get; set; }
        public int? TotalChances { get; set; }
        public string WinLoss { get; set; }
        public DateTime GameDate { get; set; }

    }

    public class GmBaseballPlayerStatReportModel
    {
        public int SeasonTeamId { get; set; }
        public string TeamName { get; set; }
        public int? AtBat { get; set; }
        public int? BatHits { get; set; }
        public int? QABs { get; set; }
        public string Average { get; set; }
        public int? PitchCount { get; set; }
        public int? PitchHits { get; set; }
        public int? BB { get; set; }
        public int? K { get; set; }
        public int? Runs { get; set; }
        public decimal? Innings { get; set; }
        public int? Errors { get; set; }
        public int? Assists { get; set; }
        public int? TotalChances { get; set; }
        public int? Win { get; set; }
        public int? Loss { get; set; }
        public int? Draw { get; set; }
        public int? NoResult { get; set; }

    }
    public class GmBaseballOrgStatReportModel : GmBaseballPlayerStatReportModel
    {


    }


    public class GmBaseballOrgStatReportByTeamModel : GmBaseballPlayerStatReportByTeamModel
    {
        public Int64 GameRosterId { get; set; }

    }

    public class GmGamePlayersStatModel
    {
        public Int64 GameRosterId { get; set; }
        public int PlayerId { get; set; }
        public int UserId { get; set; }
        public string PlayerName { get; set;}
        private object _playerStat;
        public object PlayerStat
        {
            get
            {
                return _playerStat == null ? null : JsonConvert.DeserializeObject(_playerStat.ToString());
            }
            set { _playerStat = value; }
        }
    }
    public class GmBaseballPlayerStatModel
    {
        public Int64 GameRosterId { get; set; }
        public int PlayerId { get; set; }
        public int BaseballPlayerStatId { get; set; }
        public int? AtBat { get; set; }
        public int? BatHits { get; set; }
        public int? QABs { get; set; }
        public string Average { get; set; }
        public int? PitchCount { get; set; }
        public int? PitchHits { get; set; }
        public int? BB { get; set; }
        public int? K { get; set; }
        public int? Runs { get; set; }
        public decimal? Innings { get; set; }
        public int? Errors { get; set; }
        public int? Assists { get; set; }
        public int? TotalChances { get; set; }
        public string Comments { get; set; }

        public string GamewinLoss { get; set; }

    }

    public class GmSoftballPlayerStatModel
    {
        public Int64 GameRosterId { get; set; }
        public int PlayerId { get; set; }
        public int SoftballPlayerStatId { get; set; }
        public int? AtBat { get; set; }
        public int? BatHits { get; set; }
        public int? QABs { get; set; }
        public string Average { get; set; }
        public int? PitchCount { get; set; }
        public int? PitchHits { get; set; }
        public int? BB { get; set; }
        public int? K { get; set; }
        public int? Runs { get; set; }
        public decimal? Innings { get; set; }
        public int? Errors { get; set; }
        public int? Assists { get; set; }
        public int? TotalChances { get; set; }
        public string Comments { get; set; }

        public string GamewinLoss { get; set; }

    }

    public class PlayerSeasonTeamStatBaseball
    {
        public Int64 GameRosterId { get; set; }
        public int PlayerId { get; set; }
        public int BaseballPlayerStatId { get; set; }
        public int? AtBat { get; set; }
        public int? BatHits { get; set; }
        public int? QABs { get; set; }
        public string Average { get; set; }
        public int? PitchCount { get; set; }
        public int? PitchHits { get; set; }
        public int? BB { get; set; }
        public int? K { get; set; }
        public int? Runs { get; set; }
        public decimal? Innings { get; set; }
        public int? Errors { get; set; }
        public int? Assists { get; set; }
        public int? TotalChances { get; set; }
        public string Comments { get; set; }

        public string GamewinLoss { get; set; }

    }
    public class PlayerSeasonTeamStatSummeryBaseball
    {


        public int? AtBat { get; set; }
        public int? BatHits { get; set; }
        public int? QABs { get; set; }
        public int? BB { get; set; }
        public int? Runs { get; set; }
        public string BattingAverage { get; set; }
        public int? K { get; set; }
        public decimal? Innings { get; set; }
        public int? Errors { get; set; }
        public int? Assists { get; set; }
        public int? TotalChances { get; set; }
        public int? PitchCount { get; set; }
        public int? PitchHits { get; set; }




    }
    public class GmSoccerPlayerStatModel
    {
        public Int64 GameRosterId { get; set; }
        public int PlayerId { get; set; }
        public int SoccerPlayerStatId { get; set; }
        public bool? GameStarted { get; set; }
        public int? MinutesPlayed { get; set; }
        public int? Goals { get; set; }
        public int? Assists { get; set; }
        public int? PenaltyMissed { get; set; }
        public int? YellowCards { get; set; }
        public int? RedCards { get; set; }
        public int? ShotsOnGoal { get; set; }
        public int? FoulsCommitted { get; set; }
        public int? OwnGoal { get; set; }
        //public int? GamePlayed { get; set; }


        public int? Shots { get; set; }
        public int? FoulsSuffered { get; set; }
        public int? Tackles { get; set; }
        public int? OpponentShotsOnGoal { get; set; }

        public int? GoalSaves { get; set; }
        public int? PenaltySaves { get; set; }

        public decimal? SavePercentage { get; set; }
        public string Comments { get; set; }

        public string GamewinLoss { get; set; }
    }


    public class GamePlayerBaseballStat : GmBaseballPlayerStatModel
    {
        public int UserId { get; set; }
        public string PlayerName { get; set; }

    }

    public class GamePlayerSoccerStat : GmSoccerPlayerStatModel
    {
        public int UserId { get; set; }
        public string PlayerName { get; set; }
    }
    public class PlayerSeasonTeamStatSummerySoccer
    {
        public int GamePlayed { get; set; }
        public int PlayerId { get; set; }
        public int TotalDurations { get; set; }
        public int GoalSaves { get; set; }
        public int Assists { get; set; }
    }
    public class PlayerSeasonTeamStatSoccer
    {
        public int MinutesPlayed { get; set; }
        public int Goals { get; set; }
        public int Assists { get; set; }
        public int PenaltyMissed { get; set; }
        public int YellowCards { get; set; }
        public int RedCards { get; set; }
        public int ShotsOnGoal { get; set; }
        public int FoulsCommitted { get; set; }
        public int OwnGoal { get; set; }
        public int Shots { get; set; }
        public int FoulsSuffered { get; set; }
        public int Tackles { get; set; }
        public int OpponentShotsOnGoal { get; set; }
        public int GoalSaves { get; set; }
        public int PenaltySaves { get; set; }
        public decimal SavePercentage { get; set; }


    }




    //public class GameManagementPlayerStatModel
    //{
    //    public int OrgStatTypeId { get; set; }
    //    public int GameStatisticsId { get; set; }
    //    public decimal? StatScore { get; set; }
    //}

    public class GameManagementPlayerStatInputModel
    {
        [StoredProcAttributes.Name("PlayerGameStatId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerGameStatId { get; set; }

        [StoredProcAttributes.Name("PlayerId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerId { get; set; }

        [StoredProcAttributes.Name("GameRosterId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 GameRosterId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowDeleted")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowDeleted { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }

    }

    public class SoccerGameRosterPlayerStatInputModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("SoccerPlayerStatId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SoccerPlayerStatId { get; set; }

        [StoredProcAttributes.Name("GameRosterId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 GameRosterId { get; set; }

        [StoredProcAttributes.Name("PlayerId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerId { get; set; }

        [StoredProcAttributes.Name("GameStarted")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? GameStarted { get; set; }

        [StoredProcAttributes.Name("MinutesPlayed")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? MinutesPlayed { get; set; }

        [StoredProcAttributes.Name("Goals")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? Goals { get; set; }

        //[StoredProcAttributes.Name("Average")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        //public decimal? Average { get; set; }

        [StoredProcAttributes.Name("Assists")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? Assists { get; set; }

        [StoredProcAttributes.Name("PenaltyMissed")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PenaltyMissed { get; set; }

        [StoredProcAttributes.Name("YellowCards")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? YellowCards { get; set; }

        [StoredProcAttributes.Name("RedCards")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RedCards { get; set; }

        [StoredProcAttributes.Name("ShotsOnGoal")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ShotsOnGoal { get; set; }

        [StoredProcAttributes.Name("FoulsCommitted")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? FoulsCommitted { get; set; }

        [StoredProcAttributes.Name("OwnGoal")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OwnGoal { get; set; }

        [StoredProcAttributes.Name("GamePlayed")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? GamePlayed { get; set; }

        [StoredProcAttributes.Name("GoalSaves")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? GoalSaves { get; set; }

        [StoredProcAttributes.Name("PenaltySaves")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PenaltySaves { get; set; }

        [StoredProcAttributes.Name("SavePercentage")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? SavePercentage { get; set; }

        [StoredProcAttributes.Name("Shots")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? Shots { get; set; }

        [StoredProcAttributes.Name("FoulsSuffered")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? FoulsSuffered { get; set; }

        [StoredProcAttributes.Name("OpponentShotsOnGoal")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OpponentShotsOnGoal { get; set; }

        [StoredProcAttributes.Name("Tackles")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? Tackles { get; set; }

        [StoredProcAttributes.Name("Comments")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Comments { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }
    }

    #region Soccer

    public class GmSoccerOrgStatReportModel
    {
        public int SeasonTeamId { get; set; }
        public string TeamName { get; set; }
        public int GoalsFor { get; set; }
        public int GoalsAgainst { get; set; }
        public int YellowCards { get; set; }
        public int RedCards { get; set; }
        public int Win { get; set; }
        public int Loss { get; set; }
        public int Draw { get; set; }
        public int NoResult { get; set; }
    }

    public class GmSoccerPlayerStatReportModel
    {
        public int SeasonTeamId { get; set; }
        public string TeamName { get; set; }
        public int GoalsFor { get; set; }
        public int GoalsAgainst { get; set; }
        public int YellowCards { get; set; }
        public int RedCards { get; set; }
        public int Win { get; set; }
        public int Loss { get; set; }
        public int Draw { get; set; }
        public int NoResult { get; set; }
    }

    public class GmSoccerOrgStatReportByTeamModel
    {
        public DateTime GameDate { get; set; }
        public Int64 GameRosterId { get; set; }
        public string RosterName { get; set; }
        public int SeasonTeamId { get; set; }
        public string TeamName { get; set; }
        public string OpponentTeamName { get; set; }
        public int? OpponentTeamId { get; set; }
        public int? GoalsFor { get; set; }
        public int? Assists { get; set; }
        public int? PenaltyMissed { get; set; }
        public int? YellowCards { get; set; }
        public int? RedCards { get; set; }
        public int? FoulsCommitted { get; set; }
        public int? FoulsSuffered { get; set; }
        public int? OwnGoal { get; set; }
        public int? Shots { get; set; }
        public int? ShotsOnGoal { get; set; }
        public int? Tackles { get; set; }
        public int? OpponentShotsOnGoal { get; set; }
        public int? GoalsAgainst { get; set; }
        public int? GoalDifference { get; set; }
        public string WinLoss { get; set; }
    }

    public class GmSoccerPlayerStatReportByTeamModel
    {
        public DateTime GameDate { get; set; }
        public Int64 GameRosterId { get; set; }
        public string RosterName { get; set; }
        public int SeasonTeamId { get; set; }
        public string TeamName { get; set; }
        public string OpponentTeamName { get; set; }
        public int? PlayerId { get; set; }
        public bool? GameStarted { get; set; }
        public int? MinutesPlayed { get; set; }
        public int? Goals { get; set; }
        public int? Assists { get; set; }
        public int? PenaltyMissed { get; set; }
        public int? YellowCards { get; set; }
        public int? RedCards { get; set; }
        public int? FoulsCommitted { get; set; }
        public int? FoulsSuffered { get; set; }
        public int? OwnGoal { get; set; }
        public int? Shots { get; set; }
        public int? ShotsOnGoal { get; set; }
        public int? Tackles { get; set; }
        public int? OpponentShotsOnGoal { get; set; }
        public int? GoalSaves { get; set; }
        public int? PenaltySaves { get; set; }
        public decimal? SavePercentage { get; set; }
        public string WinLoss { get; set; }
        public string Comments { get; set; }
    }
    #endregion


    public class PerformanceCenterStatSummaryModel
    {
        public int TotalGamePlayed { get; set; }
        public int TotalScore { get; set; }
        public string FieldName { get; set; }
        private object _stats;
        public object Stats
        {
            get
            {
                return _stats == null ? null : JsonConvert.DeserializeObject(_stats.ToString());
            }
            set { _stats = value; }
        }
    }
}
