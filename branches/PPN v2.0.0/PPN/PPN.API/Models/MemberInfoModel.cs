using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace PPN.API.Models
{
    public class MemberInfoDdl
    {
        public IEnumerable<SelectModel> MemberTypes { get; set; }

        public IEnumerable<SelectModel> Sports { get; set; }

        public IEnumerable<SelectModel> Ethnicity { get; set; }

        public IEnumerable<SelectModel> Countries { get; set; }

        public IEnumerable<SelectModel> SecurityQuestions { get; set; }

        public IEnumerable<SelectModel> HeightUnits { get; set; }

        public IEnumerable<SelectModel> WeightUnits { get; set; }
    }

    public class OrgInfoDdl
    {
        public IEnumerable<SelectModel> JoinReason { get; set; }

        //public IEnumerable<SelectModel> OrganizationQuestions { get; set; }

    }

    public class OrgInformation
    {
        public IEnumerable<SelectModel> Sports { get; set; }

        public IEnumerable<SelectModel> OrganizationQuestions { get; set; }
    }

    public class OrgProfileDdl
    {
        public IEnumerable<SelectModel> Sports { get; set; }

        public IEnumerable<SelectModel> Countries { get; set; }
    }

    public class UserUniformModel
    {
        public int UserUniformId { get; set; }
        public DateTime? CreatedDate { get; set; }
        public int UserId { get; set; }
        public int UniformId { get; set; }
        public string SizeMeasurement { get; set; }
    }

    public class BiometricsKpmModel
    {
        public string BioCategoryName { get; set; }
        public decimal? MeasuredValue { get; set; }
        public int? MeasurementUnitId { get; set; }
        public DateTime MeasuredDate { get; set; }
    }


}