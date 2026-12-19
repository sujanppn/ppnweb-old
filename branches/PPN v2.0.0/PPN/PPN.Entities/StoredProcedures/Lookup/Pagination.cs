
using System;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.Lookup
{
    public class PaginationModel
    {
        public Pagination Pagination { get; set; }
    }
   

    public partial class Pagination
    {
        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("TotalRecords")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int TotalRecords { get; set; }

        [StoredProcAttributes.Name("TotalPages")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int TotalPages { get; set; }

    }
}
