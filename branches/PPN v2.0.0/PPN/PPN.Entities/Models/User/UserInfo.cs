using System;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.AspNet.Identity;
using Repository.Pattern.Ef6;
using System.Collections.Generic;
using PPN.Entities.Models.Lookups;
using System.Data.Entity.ModelConfiguration;

namespace PPN.Entities.Models.User
{
    public partial class UserInfo : Entity, IUser
    {
        public UserInfo()
        {
          //  this.Address = new List<Address>();
        }
        public int UserId { get; set; }
        public string DefUserId { get; set; }
        public Guid UserCode { get; set; }
        public string UserName { get; set; }
        public string FirstName { get; set; }
        public string MiddleName { get; set; }
        public string LastName { get; set; }
        public string UserEmail { get; set; }
        public string UserPassword { get; set; }
        public Guid? OneTimePass { get; set; }
        public bool EmailVerified { get; set; }
        public bool ReceiveInfo { get; set; }
        public string ReferenceFrom { get; set; }
        public DateTime RegisterDate { get; set; }
        public bool PreventLogin { get; set; }
        public bool InitialPasswordChange { get; set; }
        public string PreventLoginNote { get; set; }
        public Nullable<DateTime> LastLogin { get; set; }
        public Int16 UserStatus { get; set; }
        public DateTime CreatedDate { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }
        public int EditionCategoryId { get; set; }
        public bool? FirstLoggedin { get; set; }
        public bool? DontSendEmail { get; set; }
       // public virtual ICollection<Address> Address { get; set; }
        //[ForeignKey("MemberTypeId")]
        //public virtual MemberType MemberType { get; set; }

        [ForeignKey("EditionCategoryId")]
        public virtual EditionCategory EditionCategory{ get; set; }

        public virtual ICollection<Guardian> Guardian { get; set; }

        [NotMapped]
        public virtual string Id 
        { 
            get { return UserId.ToString(); } 
            set { UserId = int.Parse(value); } 
        }
        [NotMapped]
        public virtual string FullName
        {
            get { return this.FirstName + " " + this.LastName; }
        }

       

    }

    public class UnverifiedPlayer: Entity
    {
        public int UnverifiedplayerId { get; set; }
        public string FirstName { get; set;}
        public string UserName { get; set; }
        public int OrganizationId { get; set; }
        public DateTime CreatedDate { get; set; }
        public bool IsVerified { get; set; }
        public int SeasonId { get; set; }

    }


    public class UnverifiedPlayerMap : EntityTypeConfiguration<UnverifiedPlayer>
    {
        public UnverifiedPlayerMap()
        {
            // Primary Key
            this.HasKey(t => t.UnverifiedplayerId);
            this.ToTable("UnverifiedPlayer");

        }
    }



}
