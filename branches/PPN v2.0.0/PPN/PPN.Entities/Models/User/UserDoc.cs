using System;
using Repository.Pattern.Ef6;
using PPN.Entities.Models.Lookups;
using System.ComponentModel.DataAnnotations.Schema;

namespace PPN.Entities.Models.User
{
    public class UserDoc : Entity
    {
        public int UserDocId { get; set; }
        public Nullable<int> UserId { get; set; }
        public Nullable<int> DocumentTypeId { get; set; }
        public string DocumentTypeName { get; set; }
        public string PhysicalDocumentName { get; set; }
        public string DocumentPath { get; set; }
        public string FileType { get; set; }
        public bool? IsSystemDoc { get; set; }
        public bool? ShareWithRecCoach { get; set; }
        public Guid? DocumentGUID { get; set; }
        //public Nullable<int> VisibilityMode { get; set; }
        public bool IsActive { get; set; }
        public Nullable<int> CreatedBy { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<int> DeletedBy { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }
        [ForeignKey("DocumentTypeId")]
        public virtual DocumentType DocumentType { get; set; }
        [ForeignKey("UserId")]
        public virtual UserInfo UserInfo { get; set; }
        [ForeignKey("CreatedBy")]
        public virtual UserInfo CreatedByUserInfo { get; set; }
        [ForeignKey("UpdatedBy")]
        public virtual UserInfo UpdatedByUserInfo { get; set; }
        [ForeignKey("DeletedBy")]
        public virtual UserInfo DeletedByUserInfo { get; set; }
    }
}
