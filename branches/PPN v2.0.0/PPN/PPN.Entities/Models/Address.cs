using System;
using PPN.Entities.Models.Lookups;
using Repository.Pattern.Ef6;
using PPN.Entities.Models.User;
using System.ComponentModel.DataAnnotations.Schema;
using PPN.Entities.Models.Organization;
using CodeFirstStoredProcs;

namespace PPN.Entities.Models
{
    public class Address : Entity
    {
        public int AddressId { get; set; }
        public Nullable<int> UserId { get; set; }
        public Nullable<int> OrganizationId { get; set; }
        public string AddressOf { get; set; }
        public Nullable<int> AddressType { get; set; }
        public string Address1 { get; set; }
        public string Address2 { get; set; }
        public string ApartmentSuite { get; set; }
        public string City { get; set; }
        public Nullable<int> StateId { get; set; }
        public int CountryId { get; set; }
        public string ZipCode { get; set; }
        public bool IsActive { get; set; }
        public DateTime CreatedDate { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string PhoneNumber { get; set; }
        public string Email { get; set; }
        public int? CreatedBy { get; set; }
        public int? UpdatedBy { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }

        [ForeignKey("CountryId")]
        public virtual Country Country { get; set; }
        [ForeignKey("UserId")]
       // [NotMapped]
        public virtual UserInfo UserInfo { get; set; }

        [ForeignKey("StateId")]
        public virtual StateProvince StateProvince { get; set; }

        [ForeignKey("OrganizationId")]
        public virtual OrganizationInfo OrganizationInfo { get; set; }
    }
    public partial class Address_UpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("AddressId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? AddressId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("AddressOf")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string AddressOf { get; set; }

        [StoredProcAttributes.Name("AddressType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int AddressType { get; set; }

        [StoredProcAttributes.Name("Address1")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Address1 { get; set; }

        [StoredProcAttributes.Name("Address2")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Address2 { get; set; }

        [StoredProcAttributes.Name("City")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string City { get; set; }

        [StoredProcAttributes.Name("StateId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? StateId { get; set; }

        [StoredProcAttributes.Name("CountryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? CountryId { get; set; }

        [StoredProcAttributes.Name("ZipCode")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ZipCode { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsActive { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

        [StoredProcAttributes.Name("UpdatedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? UpdatedDate { get; set; }

        [StoredProcAttributes.Name("DeletedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? DeletedDate { get; set; }

        [StoredProcAttributes.Name("ApartmentSuite")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ApartmentSuite { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? CreatedBy { get; set; }

        [StoredProcAttributes.Name("UpdatedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? UpdatedBy { get; set; }

        [StoredProcAttributes.Name("FirstName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string FirstName { get; set; }

        [StoredProcAttributes.Name("LastName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string LastName { get; set; }

        [StoredProcAttributes.Name("PhoneNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PhoneNumber { get; set; }

        [StoredProcAttributes.Name("Email")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Email { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(50)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(50)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }

    }


}
