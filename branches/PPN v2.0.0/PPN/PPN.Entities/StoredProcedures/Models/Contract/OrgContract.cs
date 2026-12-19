using System;
using System.Data;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.Contract
{
    public partial class OrgContractTypeGetInput
    {
        [StoredProcAttributes.Name("ContractTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ContractTypeId { get; set; }

        [StoredProcAttributes.Name("OrgId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgId { get; set; }

        [StoredProcAttributes.Name("ContractName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ContractName { get; set; }

        [StoredProcAttributes.Name("Cost")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public double Cost { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsActive { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }


        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

    }

    public partial class OrgContractTypeUpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("ContractTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ContractTypeId { get; set; }

        [StoredProcAttributes.Name("OrgId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgId { get; set; }

        [StoredProcAttributes.Name("ContractName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ContractName { get; set; }

        [StoredProcAttributes.Name("ContractFile")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ContractFile { get; set; }

        [StoredProcAttributes.Name("Cost")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Money)]
        public decimal? Cost { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsActive { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }

    }

    public class OrgContractTypeModel
    {
        public int ContractTypeId { get; set; }
        public int OrgId { get; set; }
        public decimal? Cost { get; set; }
        public bool? IsActive { get; set; }
        public string ContractName { get; set; }
        public bool? HasContractFile { get; set; }
        public string ContractFile { get; set; }

    }

    public class OrgContractTypeWithUsageModel
    {
        public int ContractTypeId { get; set; }
        public int OrgId { get; set; }
        public decimal? Cost { get; set; }
        public bool? IsActive { get; set; }
        public string ContractName { get; set; }
        public bool? HasContractFile { get; set; }
        public string ContractFile { get; set; }
        public bool AlreadyUsed { get; set; }

    }

}
