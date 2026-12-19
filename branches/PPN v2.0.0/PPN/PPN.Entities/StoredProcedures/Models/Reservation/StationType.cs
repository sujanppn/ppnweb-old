
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using CodeFirstStoredProcs;
using System.Data;
using System.ComponentModel.DataAnnotations;
using Repository.Pattern.Ef6;


namespace PPN.Entities.StoredProcedures.Models.Reservation
{
    public class StationType 
    {
        public int StationTypeId { get; set; }

        [Required(ErrorMessage = "Station Type is required.")]
        public string StationTypeName { get; set; }
        public string LookupName { get; set; }
        public bool IsActive { get; set; }
    }

    public class StationTypeSelectListModel {
        public int StationTypeId { get; set; }
        [Display(Name= "Activity Area Type")]
        public string StationTypeName { get; set; }

        [Display(Name = "Is Active")]
        public bool IsActive { get; set; }
        [Display(Name = "Lookup Name")]
        public string LookupName { get; set; }
    }

    public class StationTypeSaveInputModel {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("StationTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int StationTypeId { get; set; }

        [StoredProcAttributes.Name("StationTypeName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string StationTypeName { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsActive { get; set; }

        [StoredProcAttributes.Name("LookupName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string LookupName { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.BigInt)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public long ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }
}
