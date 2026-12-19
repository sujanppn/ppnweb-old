using PPN.Entities.Models.Sports;
using PPN.Entities.Models.Measurement;
using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;
using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.ProgramBuilder
{
    public class PBActivityType:Entity
    {
        public int PBActivityTypeId { get; set; }
        public string ActivityTypeName { get; set; }
        public string LookupName { get; set; }
        public int DisplayOrder { get; set; }
        public bool IsActive { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
    }
    public class PBActivityCategory : Entity
    {
        public int PBActivityCategoryId { get; set; }
        public string ActivityCategoryName { get; set; }
        public int PBActivityTypeId { get; set; }
        public int? SportsId { get; set; }
        public string LookupName { get; set; }
        public int DisplayOrder { get; set; }
        public bool IsActive { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }

        public PBActivityType ActivityType { get; set; }

        public SportsType SportsType { get; set; }
    }

    public class ActivityGroup : Entity
    {
        public int ActivityGroupId { get; set; }
        public int? SportsId { get; set; }
        public string ActivityGroupName { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }

        public int? PBTemplateCategoryId { get; set; }

        public PBTemplateCategory PBTemplateCategory { get; set; }
        public SportsType SportsType { get; set; }
    }

    public class ActivityGroupPage
    {
        public int ActivityGroupId { get; set; }
        public int? SportsId { get; set; }
        public string ActivityGroupName { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }

        public int? PBTemplateCategoryId { get; set; }

        public string PBTemplateCategoryName { get; set; }

        public string SportsName { get; set; }
    }


    public class PBTemplateCategory : Entity
    {
        public int PBTemplateCategoryId { get; set; }
        public string PBTemplateCategoryName { get; set; }
      //  public string DisplayName { get; set; }
        public int DisplayOrder { get; set; }
        public bool IsActive { get; set; }
        public string LookupName { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
        public bool? ForActivityBuilder { get; set; }
    }

    public class PBTemplateCategoryActivityType : Entity
    {
        public int PBTemplateCategoryId { get; set; }
        public int PBActivityTypeId { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
    }

    public class PBActivityTypeCategory : Entity
    {
        public int PBActivityTypeCategoryId { get; set; }
        public int PBTemplateCategoryId { get; set; }
        public int PBActivityTypeId { get; set; }
        public int? SportsId { get; set; }
        public int PBActivityCategoryId { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }

        public PBTemplateCategory PbTemplateCategory { get; set; }
        public SportsType  SportsType { get; set; }
        public PBActivityType PbActivityType { get; set; }
        public PBActivityCategory PBActivityCategory { get; set; }
    }

    public class PBActivity: Entity
    {
        public int PBActivityId { get; set; }
        [Required]
        public string ActivityName { get; set; }
        public int? PBTemplateCategoryId { get; set; }
        public int PBActivityTypeId { get; set; }
        public int PBActivityCategoryId { get; set; }
        public int? SuggestedDuration { get; set; }
        public string SecurityType { get; set; }
        //public string SecurityTypeFullName { get; set; }
        public decimal? Price { get; set; }
        public int? MeasurementTypeId { get; set; }
        public int? MeasurementUnitId { get; set; }
        public int? MeasurementTypeId2 { get; set; }
        public int? MeasurementUnitId2 { get; set; }
        public int? MeasurementTypeId3 { get; set; }
        public int? MeasurementUnitId3 { get; set; }
        public int? TotalSets { get; set; }
        public int? TotalReps { get; set; }
        public string Tempo { get; set; }
        public bool? UseSet { get; set; }

        public DateTime? DeletedDate { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }

        public PBActivityType PbActivityType { get; set; }
        public PBActivityCategory PBActivityCategory { get; set; }
        //added by raj
        public PBTemplateCategory pbTemplateCategory { get; set; }
        public bool? IsPublished { get; set; }
        public bool? IsActive { get; set; }
        //public bool UseSet { get; set; }
        public bool? UseinKPM { get; set; }
        public bool? IsLowestBest1 { get; set; }
        public bool? IsLowestBest2 { get; set; }
        public bool? IsLowestBest3 { get; set; }

        //public int? TotalSets { get; set; }
        //public int? TotalReps { get; set; }
    }

    //raj testmodel for output list on PbactivitySystemTypeList
    public class PBActivityFinal 
    {
        public int PBActivityId { get; set; }
        public string ActivityName { get; set; }

        public string SecurityType { get; set; }
        public string PBTemplateCategoryName { get; set; }
        public string PBactivityTypeName { get; set; }
        public string PBActivityCategoryName { get; set; }

        public string MeasurementType { get; set; }

        public string MeasurementUnit { get; set; }
        public string MeasurementType2 { get; set; }

        public string MeasurementUnit2 { get; set; }
        public string MeasurementType3 { get; set; }

        public string MeasurementUnit3 { get; set; }

        public bool? IsPublished { get; set; }
        public bool? IsActive { get; set; }
        public bool? UseSet { get; set; }
        public bool? UseinKPM { get; set; }
        public bool? IsLowestBest1 { get; set; }
        public bool? IsLowestBest2 { get; set; }
        public bool? IsLowestBest3 { get; set; }

        public int? TotalSets { get; set; }
        public int? TotalReps { get; set; }

    }

 
    public class PBActivityCategoryTypeInput
    {
        public int PBActivityTypeId { get; set; }
        public int? SportId { get; set; }
    }
}
