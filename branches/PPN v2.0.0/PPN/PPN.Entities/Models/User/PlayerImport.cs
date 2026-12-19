using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Repository.Pattern.Ef6;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.Models.User
{
    public class PlayerImport : Entity
    {
        public int SerialNumber { get; set; }
        public int ImportNumber { get; set; }
        public DateTime ImportDate { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string PlayerEmail { get; set; }
        public DateTime? DateOfBirth { get; set; }
        public string Gender { get; set; }
        public string PhoneNumber { get; set; }
        public DateTime? JoinDate { get; set; }
        public int? JerseyNumber { get; set; }
        public string ParentEmail { get; set; }
        public int? OrganizationId { get; set; }
        public int? SeasonId { get; set; }
        public string HitDominantSide { get; set; }
        public string ThrowDominantSide { get; set; }
        public bool? ImportedFlag { get; set; }
        public int? PlayerPositionId { get; set; }
        public string PlayerPositionName { get; set; }
        public int? SportsId { get; set; }
    }

    public class InsertImportedPlayer
    {
        public int ImportNumber { get; set; }
        public int OrganizationId { get; set; }
    }

    public class ImportErrorLog
    {
        public int ErrorLogId { get; set; }
        public int SerialNumber { get; set; }
        public int ImportNumber { get; set; }
        public int ErrorNumber { get; set; }
        public string ErrorMessage { get; set; }
        public string TableName { get; set; }
        public DateTime ErrorDate { get; set; }
        public int ImportBy { get; set; }
        public int UserId { get; set; }
        public string ManualError { get; set; }

        //[StoredProcAttributes.Name("PageNumber")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        //public int PageNumber { get; set; }

        //[StoredProcAttributes.Name("PageSize")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        //public int PageSize { get; set; }

        //[StoredProcAttributes.Name("ShowAll")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        //public int ShowAll { get; set; }

    }

    public class PlayerImportInputModel
    {

        [StoredProcAttributes.Name("SerialNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int SerialNumber { get; set; }

        [StoredProcAttributes.Name("ImportNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ImportNumber { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? SeasonId { get; set; }

        [StoredProcAttributes.Name("ImportBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ImportBy { get; set; }
    }

    public class CoachImportInputModel
    {

        [StoredProcAttributes.Name("SerialNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int SerialNumber { get; set; }

        [StoredProcAttributes.Name("ImportNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ImportNumber { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("ImportBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ImportBy { get; set; }
    }
    public class InsertImportedPlayerFinal
    {
        public int ImportNumber { get; set; }
        public int OrganizationId { get; set; }
        public int? SeasonId { get; set; }

        public bool CoachImport { get; set; }
        public bool PlayerImport { get; set; }
        public List<ImportErrorLog> importErrorLogList { get; set; }
    }

    public partial class PlayerImport_UpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("SerialNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int SerialNumber { get; set; }

        [StoredProcAttributes.Name("ImportNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ImportNumber { get; set; }

        [StoredProcAttributes.Name("ImportDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? ImportDate { get; set; }

        [StoredProcAttributes.Name("FirstName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string FirstName { get; set; }

        [StoredProcAttributes.Name("LastName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string LastName { get; set; }

        [StoredProcAttributes.Name("PlayerEmail")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PlayerEmail { get; set; }

        [StoredProcAttributes.Name("DateOfBirth")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime DateOfBirth { get; set; }

        [StoredProcAttributes.Name("Gender")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Gender { get; set; }

        [StoredProcAttributes.Name("PhoneNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PhoneNumber { get; set; }

        [StoredProcAttributes.Name("JoinDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Date)]
        public DateTime? JoinDate { get; set; }

        [StoredProcAttributes.Name("JerseyNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? JerseyNumber { get; set; }

        [StoredProcAttributes.Name("ParentEmail")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ParentEmail { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? SeasonId { get; set; }

        [StoredProcAttributes.Name("HitDominantSide")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string HitDominantSide { get; set; }

        [StoredProcAttributes.Name("ThrowDominantSide")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ThrowDominantSide { get; set; }

        [StoredProcAttributes.Name("ImportedFlag")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? ImportedFlag { get; set; }

        [StoredProcAttributes.Name("PlayerPositionId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PlayerPositionId { get; set; }

        [StoredProcAttributes.Name("PlayerPositionName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PlayerPositionName { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        public string MsgText { get; set; }

    }


}
