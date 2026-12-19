
using System;
using System.Collections.Generic;

namespace PPN.API.ViewModel.HitterHandicap
{
    public class HHSingleDataSaveViewModel
    {
        public long EventMetaId { get; set; }
        public int? UserId { get; set; }
        public short HitterRound { get; set; }
        public short SerialNo { get; set; }
        public int? RetakeId { get; set; }
        public int Score { get; set; }
    }


    public class HitterHandicapGet
    {
        public Guid? Guid { get; set; }
        public long EventMetaId { get; set; }
        public int? UserId { get; set; }
        public bool IncludeProfile { get; set; } = false;
    }

    public class HitterHandicapRetakeSave
    {
        public long EventMetaId { get; set; }
        public DateTime RetakeDate { get; set; }
    }

    public class HitterHandicapRetakeGet
    {
        public long EventMetaId { get; set; }
        public DateTime RetakeDate { get; set; }
    }

    public class HHNotCompletedUserGetModel
    {
        public long EventMetaId { get; set; }
    }

    public class HHScoreEntryModel
    {
        public short HitterRound { get; set; }
        public short SerialNo { get; set; }
        public int Score { get; set; }
    }

    public class HHBulkUpdateViewModel
    {
        public long EventMetaId { get; set; }
        public int? UserId { get; set; }
        public int? RetakeId { get; set; }
        public List<HHScoreEntryModel> HHScoreEntryModelList { get; set; }
    }

    public class HHEventListViewModel
    {
        public Guid? Guid { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
        public string SearchText { get; set; }
        public int? OrganizationId { get; set; }
        public int? SportsId { get; set; }
        public int? UserId { get; set; }
        public string TimeZoneIdentifier { get; set; }
        public int PageNumber { get; set; }
        public int PageSize { get; set; }
        public bool ShowAll { get; set; }
    }

    public class HHPlayerListViewModel
    {
        public long EventMetaId { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public bool ShowAll { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public string RootUrl { get; set; }
    }

    public class HHCanExecuteGetModel
    {
        public long EventMetaId { get; set; }
    }

}