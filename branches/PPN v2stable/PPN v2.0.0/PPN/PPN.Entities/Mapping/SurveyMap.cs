using PPN.Entities.Models.Survey;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping
{
    public class SurveyMap : EntityTypeConfiguration<Survey>
    {


        public SurveyMap()
        {
            this.HasKey(t => t.SurveyId);
            this.ToTable("Survey");
        }
    }

    public class SurveyQuestionMap : EntityTypeConfiguration<SurveyQuestion>
    {

        public SurveyQuestionMap()
        {
            this.HasKey(t => t.QuestionId);

            this.HasRequired(p => p.Survey)
            .WithMany(c => c.SurveyQuestions)
            .HasForeignKey(p => p.SurveyId);
            this.ToTable("SurveyQuestion");
        }

    }

    public class QuestionOptionMap : EntityTypeConfiguration<QuestionOption>
    {

        public QuestionOptionMap()
        {
            this.HasKey(t => t.QuestionOptionId);
            this.ToTable("QuestionOption");

        }

    }

    public class QuestionTypeMap : EntityTypeConfiguration<QuestionType>
    {


        public QuestionTypeMap()
        {
            this.HasKey(t => t.QuestionTypeId);
            this.ToTable("QuestionType");
        }
    }
}
