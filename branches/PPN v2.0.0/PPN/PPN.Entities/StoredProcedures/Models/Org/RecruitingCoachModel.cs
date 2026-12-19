using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;
using System.Threading.Tasks;
using System.ComponentModel.DataAnnotations;

namespace PPN.Entities.StoredProcedures.Models.Org
{
    public class GetRecruitingCoachInputModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("GetFromAllOrganization")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public bool? GetFromAllOrganization { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ShowAll { get; set; }

        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Field { get; set; }

        [StoredProcAttributes.Name("Dir")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Dir { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string SearchText { get; set; }
    }

    public class RecruitingCoachOutputModel
    {
        public int RecruitingCoachId { get; set; }
        public string CoachName { get; set; }
        public int? OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public string Address { get; set; }
        public string PhoneNo { get; set; }
        public string Email { get; set; }
        public string Institute { get; set; }
        public int? DesignationId { get; set; }
        public string DesignationName { get; set; }
        public int? SportsId { get; set; }
        public string SportsName { get; set; }
        public string Notes { get; set; }
    }

    public class RecruitingCoachOutputModel_Pagination
    {
        public List<RecruitingCoachOutputModel> RecruitingCoachList { get; set; }
        public Pagination Pagination { get; set; }
    }
}
