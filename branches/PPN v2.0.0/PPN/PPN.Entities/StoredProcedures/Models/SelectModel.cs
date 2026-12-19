using System;
using System.Data;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models
{

    public class RequestingUserPaginigInputModel
    {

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
    public class CommonOrgBasicPagingInputModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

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
    public class CommonOrgBasicTimeZonePagingInputModel : CommonOrgBasicPagingInputModel
    {


        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

    }

    public class CommonOrgPagingInputModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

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

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }

        [StoredProcAttributes.Name("Dir")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Dir { get; set; }

        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Field { get; set; }
    }
    public partial class MySelectModel
    {
        public int Id { get; set; }
        public string Value { get; set; }

        // public string LookupName { get; set; }

    }

    public partial class MySelectModelWithLookup
    {
        public int Id { get; set; }
        public string Value { get; set; }
        public string LookupName { get; set; }

    }

    public partial class PPNPackage
    {
        public int PPNPackageId { get; set; }
        public string PackageName { get; set; }
        public decimal MonthlyFee { get; set; }
        public decimal YearlyFee { get; set; }
        public bool IsActive { get; set; }
        public string LookUpName { get; set; }

    }



    public partial class HierarchicalSelectModel
    {
        public int Id { get; set; }
        public string Value { get; set; }
        public int? ParentId { get; set; }

    }

    public class MySelectModelString
    {
        public string Id { get; set; }
        public string Value { get; set; }
    }

    public class DateSelectModel
    {
        public string Name { get; set; }
        public DateTime? Value { get; set; }
    }

    public class NameCountSelectModel
    {
        public string Name { get; set; }
        public int Count { get; set; }
    }

    public class ExtraSelectModel
    {
        public int Id { get; set; }
        public string Value { get; set; }
        public string SecondaryValue { get; set; }
    }

    public class IdEmailArrayModel
    {
        public int Id { get; set; }
        public string Email { get; set; }
    }

    public class IdList
    {
        public int Id { get; set; }
    }

    public class IdBillTobePaidModel
    {
        public int Id { get; set; }
        public bool HasCreditCard { get; set; }
        public bool EnableAutoPayment { get; set; }
    }

    public class MySelectModelWithChecked
    {
        public int Id { get; set; }
        public string Value { get; set; }
        public bool IsChecked { get; set; }
    }

    public class ContactInfoOfParentOrg
    {
        //public int OrgId { get; set; }
        //public string CurrentOrgName { get; set; }
        public string ParentOrganizationName { get; set; }
        public string ParentOrgEmail { get; set; }
        public string ParentOrgPhoneNumber { get; set; }
    }
}
