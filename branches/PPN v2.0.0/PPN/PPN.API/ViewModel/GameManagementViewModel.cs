using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;
using System.Xml.Serialization;

namespace PPN.API.ViewModel
{
    public class GameManagementViewModel
    {
    }

    public class GameRosterTeamScoreViewModel
    {
        [Display(Name = "GameRosterId")]
        [Required(ErrorMessage = "The GameRosterId is required.")]
        [Range(1, Int64.MaxValue, ErrorMessage = "TheGameRosterId is required.")]
        public Int64 GameRosterId { get; set; }

        [Display(Name = "Game Type")]
        [Required(ErrorMessage = "The Game Type is required.")]
        [Range(1, int.MaxValue, ErrorMessage = "Game Type is required.")]
        public int GameTypeId { get; set; }


        [Display(Name = "Is Home Game")]
        [Required(ErrorMessage = "The IsHomeGame is required.")]

        // [Range(typeof(bool), "true", "true", ErrorMessage = "The IsHomeGame is required.")]
        public bool? IsHomeGame { get; set; }
        public int[] AssignedEventUmpires { get; set; }

      
        public int? TeamScore { get; set; }
        public int? OpponentScore { get; set; }
        public string OpponentTeamName { get; set; }

        public int? OpponentTeamId { get; set; }

        public string ShortNotes { get; set; }
        public string Notes { get; set; }


        [Required(ErrorMessage = "The SeasonTeamId is required.")]
        [Range(0, int.MaxValue, ErrorMessage = "SeasonTeamId is required.")]
        public int SeasonTeamId { get; set; }

        [Display(Name = "Arrival Time")]
        [Required(ErrorMessage = "The Arrival Time is required.")]
        [Range(0, int.MaxValue, ErrorMessage = "Arrival Time is required.")]
        public int ArrivalTime { get; set; }

        //[Required]
        //public int OrganizationId { get; set; }
    }

    [XmlType(TypeName = "StatType")]
    public class GameManagementPlayerStatViewModel
    {
        [Required]
        [Display(Name = "Stat Type")]
        public int? StatTypeId { get; set; }
        public List<GameManagementStatViewModel> GameStats { get; set; }

    }
    [XmlType(TypeName = "GameStat")]
    public class GameManagementStatViewModel
    {
        [Required]
        [Display(Name = "GameStatId")]
        public int GameStatId { get; set; }
        public decimal? GameStatValue { get; set; }
    }

    //public class GameManagementPlayerGameStatViewModel
    //{
    //    public List<GameManagementPlayerStatViewModel> GameStat { get; set; }

    //    [Required]
    //    [Range(1, Int64.MaxValue, ErrorMessage = "GameRosterId is required.")]
    //    public Int64 GameRosterId { get; set; }

    //    [Range(1, int.MaxValue, ErrorMessage = "PlayerId is required.")]
    //    public int PlayerId { get; set; }

    //    public string Comment { get; set; }

    //}

    public class GameManagementPlayerGameStatViewModel
    {

        [Required]
        [Range(1, Int64.MaxValue, ErrorMessage = "GameRosterId is required.")]
        public Int64 GameRosterId { get; set; }

        [Range(1, int.MaxValue, ErrorMessage = "PlayerId is required.")]
        public int PlayerId { get; set; }

        public int BaseballPlayerStatId { get; set; }
        public int SoftballPlayerStatId { get; set; }
        public bool IsBaseball { get; set; }
        public bool IsSoftball { get; set; }
        public int? AtBat { get; set; }
        public int? BatHits { get; set; }
        public int? QABs { get; set; }
        //public decimal? Average { get; set; }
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
    }

    public class OrganizationTeamStatInputModel
    {
        public int? Organization { get; set; }
        public int? SeasonId { get; set; }
        public int? UserId { get; set; }
        public int? CoachId { get; set; }
    }
    public class SoccerPlayerGameStatViewModel
    {
        [Required]
        [Range(1, Int64.MaxValue, ErrorMessage = "GameRosterId is required.")]
        public Int64 GameRosterId { get; set; }

        [Range(1, int.MaxValue, ErrorMessage = "PlayerId is required.")]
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
        public int? GoalSaves { get; set; }
        public int? PenaltySaves { get; set; }
        public decimal? SavePercentage { get; set; }
        public int? Shots { get; set; }
        public int? FoulsSuffered { get; set; }
        public int? OpponentShotsOnGoal { get; set; }
        public int? Tackles { get; set; }
        public string Comments { get; set; }
    }
}