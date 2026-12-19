using CodeFirstStoredProcs;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using PPN.Entities.StoredProcedures.Models.Org;
using System.ComponentModel.DataAnnotations;

namespace PPN.Entities.StoredProcedures.Models
{
    public class ShowTicker
    {
        public DateTime StartDate { get; set; }
        public string TickerData { get; set; }
    }

    public partial class EventTicker
    {
        [StoredProcAttributes.Name("EventTickerId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int EventTickerId { get; set; }


        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("TickerData")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string TickerData { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime StartDate { get; set; }

        [StoredProcAttributes.Name("ValidUpto")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? ValidUpto { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsActive { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ShowAll { get; set; }

        //[StoredProcAttributes.Name("ShowDeleted")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        //public int ShowDeleted { get; set; }
    }

    public partial class EventTickerGetInput
    {

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("ValidUpto")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? ValidUpto { get; set; }

        [StoredProcAttributes.Name("UserTimeZone")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.NVarChar)]
        public string UserTimeZone { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ShowAll { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

    }

    public class EventTickerUpdateModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("EventTickerId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int EventTickerId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int UserId { get; set; }

        [Required]
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? SeasonTeamId { get; set; }


        [Required(ErrorMessage = "The Ticker Data  is required.")]
        [StoredProcAttributes.Name("TickerData")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string TickerData { get; set; }

        [Required(ErrorMessage = "The Start Date is required.")]
        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [Required(ErrorMessage = "The Valid Upto is required.")]
        [StoredProcAttributes.Name("ValidUpto")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? ValidUpto { get; set; }

        [StoredProcAttributes.Name("UserTimeZone")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.NVarChar)]
        public string UserTimeZone { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? CreatedBy { get; set; }

        [StoredProcAttributes.Name("UpdatedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? UpdatedDate { get; set; }

        [StoredProcAttributes.Name("UpdatedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? UpdatedBy { get; set; }

        [StoredProcAttributes.Name("DeletedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? DeletedDate { get; set; }

        [StoredProcAttributes.Name("DeletedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? DeletedBy { get; set; }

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
}
