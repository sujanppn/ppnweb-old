using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Org
{
    public class OrgSearchModel
    {
        [StoredProcAttributes.Name("Name")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Name { get; set; }

        [StoredProcAttributes.Name("FirstName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string FirstName { get; set; }

        [StoredProcAttributes.Name("LastName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string LastName { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("PlayerSearch")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool PlayerSearch { get; set; }

        [StoredProcAttributes.Name("CoachSearch")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool CoachSearch { get; set; }
        [StoredProcAttributes.Name("OrganizationSearch")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool OrganizationSearch { get; set; }

        [StoredProcAttributes.Name("Requestinguser")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int Requestinguser { get; set; }
        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PageNumber { get; set; }
        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ShowAll { get; set; }
    }

    public class SearchOutputModel
    {
        public int Id { get; set; }
        public string Name { get; set; }
        public string Email { get; set; }
        public string Image { get; set; }
        public string Type { get; set; }
        public string Status { get; set; }
    }

    public class SearchOutPaginationModel
    {
        public List<SearchOutputModel> SearchOutputModels { get; set; }
        public Pagination Pagination { get; set; }
    }
}
