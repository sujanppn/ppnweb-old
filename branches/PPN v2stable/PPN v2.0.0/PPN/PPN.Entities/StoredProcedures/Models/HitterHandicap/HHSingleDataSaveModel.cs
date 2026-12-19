using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;
using System;
using System.Collections.Generic;
using System.Data;

namespace PPN.Entities.StoredProcedures.Models.HitterHandicap
{
    public class HHSingleDataSaveModel
    {
        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public long EventMetaId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("HitterRound")]
        [StoredProcAttributes.ParameterType(SqlDbType.SmallInt)]
        public short HitterRound { get; set; }

        [StoredProcAttributes.Name("SerialNo")]
        [StoredProcAttributes.ParameterType(SqlDbType.SmallInt)]
        public short SerialNo { get; set; }

        [StoredProcAttributes.Name("Score")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int Score { get; set; }

        [StoredProcAttributes.Name("RetakeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RetakeId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

    }
    public class HHSingleDataSaveOutputModel : CommonReturnMessageModel
    {
        public short? NextHitterRound { get; set; }
        public short? NextSerialNo { get; set; }
        public short? NextRetakeNo { get; set; }
    }

    public class HHGetModel
    {
        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public long EventMetaId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("IncludeProfile")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IncludeProfile { get; set; }

        [StoredProcAttributes.Name("RootUrl")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootUrl { get; set; }

    }

    public class HHReTakeDateOutputModel
    {
        public int? LatestRetakeId { get; set; }
        public short? LatestRetakeNo { get; set; }
        public DateTime? LatestRetakeDate { get; set; }
    }



    public class HHGetOutputModel
    {
        public List<HHRoundModel> Round { get; set; }
        public List<HHRoundSummaryModel> Summary { get; set; }
        public HHReTakeDateOutputModel ReTakeDateModel { get; set; }
        public UserProfileSummaryCommon Profile { get; set; }
    }

    public class HHRoundModel
    {
        public int? HitterHandicapId { get; set; }
        public long? EventMetaId { get; set; }
        public int UserId { get; set; }
        public short? HitterRound { get; set; }
        public short? SerialNo { get; set; }
        public int? RetakeId { get; set; }
        public short? RetakeNo { get; set; }
        public int? Score { get; set; }
    }

    public class HHRoundSummaryModel
    {
        public short? HitterRound { get; set; }
        public int? RetakeId { get; set; }
        public short? RetakeNo { get; set; }
        public int? TotalScore { get; set; }
        public int? HighScore { get; set; }
        public int? LowScore { get; set; }
        public int? HitterHandicap { get; set; }
        public int? Improvement { get; set; }
        public bool IsCompleted { get; set; }
    }


    public class HHRetakeSaveModel
    {
        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public long EventMetaId { get; set; }

        [StoredProcAttributes.Name("RetakeDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime RetakeDate { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }
    }


    public class HHBlukUpdateModel
    {
        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public long EventMetaId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("RetakeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RetakeId { get; set; }

        [StoredProcAttributes.Name("HHScores")]
        [StoredProcAttributes.ParameterType(SqlDbType.Structured)]
        public IEnumerable<HitterHandicapTTModel> HHScores { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }
    }

    [StoredProcAttributes.Schema("dbo")]
    [StoredProcAttributes.TableName("UT_HitterHandicap")]
    public class HitterHandicapTTModel
    {

        [StoredProcAttributes.Name("HitterRound")]
        [StoredProcAttributes.ParameterType(SqlDbType.SmallInt)]
        public short HitterRound { get; set; }

        [StoredProcAttributes.Name("SerialNo")]
        [StoredProcAttributes.ParameterType(SqlDbType.SmallInt)]
        public short SerialNo { get; set; }

        [StoredProcAttributes.Name("Score")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int Score { get; set; }

        public class HHRetakeSaveOutputModel
        {
            public int? RetakeId { get; set; }
            public short? RetakeNo { get; set; }
            public string MsgType { get; set; }
            public string MsgText { get; set; }
        }

        public class HHRetakeGetModel
        {
            [StoredProcAttributes.Name("EventMetaId")]
            [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
            public long EventMetaId { get; set; }

            [StoredProcAttributes.Name("RetakeDate")]
            [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
            public DateTime RetakeDate { get; set; }

            [StoredProcAttributes.Name("RequestingUserId")]
            [StoredProcAttributes.ParameterType(SqlDbType.Int)]
            public int RequestingUserId { get; set; }

        }

        public class HHRetakeGetOutputModel
        {
            public List<HHRetakeGetOutput> HHRetakeGet { get; set; }
        }

        public class HHRetakeGetOutput
        {
            public int? RetakeId { get; set; }
            public long? EventMetaId { get; set; }
            public short? RetakeNo { get; set; }
            public DateTime RetakeDate { get; set; }
        }

        public class HHNotCompletedUserListModel
        {
            public int RetakeId { get; set; }
            public int RetakeNo { get; set; }
            public Int64 UserId { get; set; }
            public string FullName { get; set; }
        }

        public class HHCanExecuteModel
        {
            public bool CanExecute { get; set; }
            
        }

        public class HitterHandicapEventOutPutModel
        {
            public long EventMetaId { get; set; }
            public int RowNumber { get; set; }
            public Int64 UserId { get; set; }
            public string SeasonName { get; set; }
            public DateTime StartDate { get; set; }
            public DateTime EndDate { get; set; }
            public string EventTitle { get; set; }
            public string Location { get; set; }
        }

        public class EventListGetInputModel
        {

            [StoredProcAttributes.Name("StartDate")]
            [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
            public DateTime? StartDate { get; set; }

            [StoredProcAttributes.Name("EndDate")]
            [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
            public DateTime? EndDate { get; set; }

            [StoredProcAttributes.Name("SearchText")]
            [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
            public string SearchText { get; set; }

            [StoredProcAttributes.Name("OrganizationId")]
            [StoredProcAttributes.ParameterType(SqlDbType.Int)]
            public int? OrganizationId { get; set; }

            [StoredProcAttributes.Name("SportsId")]
            [StoredProcAttributes.ParameterType(SqlDbType.Int)]
            public int? SportsId { get; set; }


            [StoredProcAttributes.Name("TimeZoneIdentifier")]
            [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
            public string TimeZoneIdentifier { get; set; }

            [StoredProcAttributes.Name("RequestingUserId")]
            [StoredProcAttributes.ParameterType(SqlDbType.Int)]
            public int? RequestingUserId { get; set; }

            [StoredProcAttributes.Name("PageNumber")]
            [StoredProcAttributes.ParameterType(SqlDbType.Int)]
            public int PageNumber { get; set; }

            [StoredProcAttributes.Name("PageSize")]
            [StoredProcAttributes.ParameterType(SqlDbType.Int)]
            public int PageSize { get; set; }

            [StoredProcAttributes.Name("ShowAll")]
            [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
            public bool ShowAll { get; set; }
        }


        public class PlayerListGetInputModel
        {

            [StoredProcAttributes.Name("EventMetaId")]
            [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
            public long EventMetaId { get; set; }


            [StoredProcAttributes.Name("RequestingUserId")]
            [StoredProcAttributes.ParameterType(SqlDbType.Int)]
            public int? RequestingUserId { get; set; }

            [StoredProcAttributes.Name("PageNumber")]
            [StoredProcAttributes.ParameterType(SqlDbType.Int)]
            public int PageNumber { get; set; }

            [StoredProcAttributes.Name("PageSize")]
            [StoredProcAttributes.ParameterType(SqlDbType.Int)]
            public int PageSize { get; set; }

            [StoredProcAttributes.Name("ShowAll")]
            [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
            public bool ShowAll { get; set; }

            [StoredProcAttributes.Name("Dir")]
            [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
            public string Dir { get; set; }

            [StoredProcAttributes.Name("Field")]
            [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
            public string Field { get; set; }

            [StoredProcAttributes.Name("RootURL")]
            [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
            public string RootURL { get; set; }

        }

        public class HHPlayerListGetOutputModel
        {
            public List<HHPlayerListOutputModel> HHPlayerList { get; set; }
            public Pagination Pagination { get; set; }
            public HHReTakeDateOutputModel ReTakeDate { get; set; }
        }

        public class HHPlayerListOutputModel
        {
            public int? RowNumber { get; set; }
            public int? UserId { get; set; }
            public string PlayerName { get; set; }
            public string UserEmail { get; set; }
            public DateTime BirthDate { get; set; }
            public int Height { get; set; }
            public decimal? Weight { get; set; }
            public string PhoneNumber { get; set; }
            public short? GradYear { get; set; }
            public string UserStatusName { get; set; }
            public string UserStatusLookUpName { get; set; }
            public int TotalVelo { get; set; }
            public decimal? OverAllHH { get; set; }
            public string UserProfileImage { get; set; }
        }

    }
}
