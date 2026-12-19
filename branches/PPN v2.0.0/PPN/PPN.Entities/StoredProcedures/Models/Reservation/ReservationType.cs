using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using CodeFirstStoredProcs;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel;

namespace PPN.Entities.StoredProcedures.Models.Reservation
{
    public class ReservationType
    {
        public int ReservationTypeId { get; set; }
        public string TypeName { get; set; }
        public string LookupName { get; set; }
        public bool IsActive { get; set; }
    }
    public class ReservationTypeSelectListModel {
        public int ReservationTypeId { get; set; }
        [DisplayName("Reservation Type Name")]
        public string ReservationTypeName { get; set; }
        [DisplayName("Lookup Name")]
        public string LookupName { get; set; }
        [DisplayName("Is Active")]
        public bool IsActive { get; set; }
    }
    public class ReservationTypeSaveInputModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("ReservationTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ReservationTypeId { get; set; }

        [StoredProcAttributes.Name("ReservationTypeName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ReservationTypeName { get; set; }

        [StoredProcAttributes.Name("LookupName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string LookupName { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsActive { get; set; }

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
