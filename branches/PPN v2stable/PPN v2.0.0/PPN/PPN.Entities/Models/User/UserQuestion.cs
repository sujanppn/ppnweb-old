using System;
using Repository.Pattern.Ef6;
using PPN.Entities.Models.Lookups;

namespace PPN.Entities.Models.User
{
    public class UserQuestion:Entity
    {
        public int QuestionId { get; set; }
        public int EditionCategoryId { get; set; }
        public string QuestionType { get; set; }
        public string QuestionText { get; set; }
        public int DisplayOrder { get; set; }
        public bool IsActive { get; set; }
        public Nullable<int> CreatedBy { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<int> DeletedBy { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }

        public EditionCategory EditionCategory { get; set; } 
    }
}
