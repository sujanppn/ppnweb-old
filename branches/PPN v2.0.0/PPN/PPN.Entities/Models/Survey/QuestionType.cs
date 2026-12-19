using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.Survey
{
    public class QuestionType : Entity
    {
        public int QuestionTypeId { get; set; }
        public string QuestionTypeName { get; set; }
        public string LookupName { get; set; }
        public int DisplayOrder { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }
        public bool? IsFunctional { get; set; }
        public bool? CanUseOptions { get; set; }
    }
}
