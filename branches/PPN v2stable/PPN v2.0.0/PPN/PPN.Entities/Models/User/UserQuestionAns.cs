using System;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.User
{
    public class UserQuestionAns : Entity
    {
        public int SerialNumber { get; set; }
        public int UserId { get; set; }
        public int QuestionId { get; set; }
        public string AnswerText { get; set; }
        public bool IsActive { get; set; }
        public DateTime CreatedDate { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }
    }
}
