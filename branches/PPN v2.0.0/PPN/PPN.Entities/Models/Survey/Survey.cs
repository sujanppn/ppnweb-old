using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using PPN.Entities.Models.Organization;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Survey
{
    public class Survey : Entity
    {
        public int SurveyId { get; set; }
        public string SurveyName { get; set; }
        public string SurveyDescription { get; set; }
        public string SurveyInstruction { get; set; }
        public int? OrganizationId { get; set; }
        public bool? IsActive { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
        public virtual OrganizationInfo OrganizationInfo { get; set; }

        public virtual ICollection<SurveyQuestion> SurveyQuestions { get; set; }


    }

    public class SurveyQuestion : Entity
    {
        [Key]
        public int QuestionId { get; set; }
        [Required]
        public int? SurveyId { get; set; }
        
        [StringLength(1000,ErrorMessage="Characters exceeded")]
        public string Question { get; set; }
        public int QuestionTypeId { get; set; }
        public int QuestionNumber { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
        public int PageNumber { get; set; }

        public virtual Survey Survey { get; set; }
        public virtual QuestionType QuestionType { get; set; }

        public virtual ICollection<QuestionOption> QuestionOptions { get; set; }
    }

    public class QuestionOption : Entity
    {
        public int QuestionOptionId { get; set; }
         [Required]
        public int QuestionId { get; set; }
        public string OptionText { get; set; }
        public int DisplayOrder { get; set; }
        public bool CanWrite { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }

        public bool? HasBodyParts { get; set; }

        public SurveyQuestion SurveyQuestions { get; set; }
    }

    public class UserSurveyAns : Entity
    {
        [Key]
        public int UserSurveyAnsId { get; set; }
        [Required]
        public int UserSurveyId { get; set; }
        [Required]
        public int QuestionId { get; set; }
        public int? AnsOptionId { get; set; }
        public string AnsText { get; set; }
        
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }

        public int? TempAnsText { get; set; }
    }
}
