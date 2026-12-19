using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.StoredProcedures.Models.Org
{

    public class OrgEvaluationScoreBestWorstModel
    {
        //public int OrganizationId { get; set; }
        public int BestScore { get; set; }
        public int WorstScore { get; set; }
        public bool UseColorCode { get; set; }
    }
    public class OrgEvaluationScoreColorModel
    {
        public int EvaluationPoint { get; set; }
        public string EvaluationColor { get; set; }
        public string EvaluationDescription { get; set; }
    }
    public class OrgEvaluationScoreSettingsUpdate
    {
        
        [Required]
        public int OrganizationId { get; set; }
        [Required]
        public int BestScore { get; set; }
        [Required]
        public int WorstScore { get; set; }
        //public Dictionary<string, string> ScoreColorList { get; set; }
        public bool? UseColorCode { get; set; }
        public List<OrgEvaluationScoreColorModel> ScoreColorList { get; set; }
        [NotMapped]
        public string ScoreColorXML
        {
            get
            {
                var sb = new StringBuilder();
                sb.Append("<EvaluationSetting>");

                if (ScoreColorList != null && ScoreColorList.Count > 0)
                {
                    foreach (var item in this.ScoreColorList)
                    {
                        sb.Append("<Evaluation>");
                        sb.Append("<EvaluationPoint>" + item.EvaluationPoint + "</EvaluationPoint>");
                        sb.Append("<EvaluationColor>" + item.EvaluationColor + "</EvaluationColor>");
                        sb.Append("<EvaluationDescription>" + item.EvaluationDescription + "</EvaluationDescription>");
                        sb.Append("</Evaluation>");
                    }
                }
                sb.Append("</EvaluationSetting>");
                return sb.ToString();
            }
        }

    }
}
