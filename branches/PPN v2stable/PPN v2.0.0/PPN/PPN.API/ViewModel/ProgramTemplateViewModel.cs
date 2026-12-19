using PPN.Entities.StoredProcedures.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel
{
    public class ProgramTemplateUpdateViewModel
    {
      public int PBTemplateId { get; set; }
        
        public string PBTemplateName { get; set; }
        
        public int PBCateogryId { get; set; }
        
        public string Description { get; set; }
        
        public int ProgramTypeId { get; set; }

        public int PBSkillLevelId { get; set; }

        public int? MinimumAge { get; set; }

        public string SecurityType { get; set; }

        public decimal Price { get; set; }
        
        public bool? CanMakeCopy { get; set; }

        public int[] SportsIdArray { get; set; }

        public int[] AgeGroupIdArray { get; set; }
        
        public string ActivityGroupXML { get; set; }

        public string Notes { get; set; }
    }

    public class PBInitLookupsViewModel
    {
        public List<MySelectModel> ProgramTypes { get; set; }
        public List<MySelectModelWithLookup> Sports { get; set; }
        //public List<HierarchicalSelectModel> PBCategories { get; set; }
        public List<MySelectModel> SkillLevels { get; set; }
        public List<MySelectModel> ActivityTypes { get; set; }
        public List<HierarchicalSelectModel> MeasurementUnits { get; set; }

        public List<MySelectModelWithLookup> TemplateCategories { get; set; }
    }
}