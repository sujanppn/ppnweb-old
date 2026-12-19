using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using CodeFirstStoredProcs;
using System.Data;

namespace PPN.Entities.Models.Lookups
{
    public class PPNBill
    {
        //public int MyProperty { get; set; }
        //public int MyProperty { get; set; }
        //public int MyProperty { get; set; }
        //public int MyProperty { get; set; }

    }

    public class PPNBillOutput
    {
        public int PPNBillId { get; set; }
        public string BillNumber { get; set; }
        public string BillFor { get; set; }
        public string BillType { get; set; }
        public int OrganizationId { get; set; }
        public int UserId { get; set; }
        public string EffectiveFromDate { get; set; }
        public string EffectiveToDate { get; set; }
        public decimal VatAmount { get; set; }
        public string BillDate { get; set; }
        public string BillBy { get; set; }
        public string BillState { get; set; }
        public string Remarks { get; set; }
        public decimal RemainingAmount { get; set; }
        public int LicenseDtlId { get; set; }
        public string ItemName { get; set; }
        public int Quantity { get; set; }
        public decimal Rate { get; set; }
        public int TotalMonth { get; set; }
        public decimal TotalAmount { get; set; }
    }

    public class UpdateOrgBillInput
    {
        [StoredProcAttributes.Name("PPNBillId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PPNBillId { get; set; }

        [StoredProcAttributes.Name("NumberOfPlayers")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int NumberOfPlayers { get; set; }

        [StoredProcAttributes.Name("OrgLicenseDtlId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgLicenseDtlId { get; set; }

        [StoredProcAttributes.Name("TotalMonths")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int TotalMonths { get; set; }

        [StoredProcAttributes.Name("EffectiveToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime EffectiveToDate { get; set; }

        [StoredProcAttributes.Name("EffectiveFromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime EffectiveFromDate { get; set; }

        [StoredProcAttributes.Name("TotalAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? TotalAmount { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }
        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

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
