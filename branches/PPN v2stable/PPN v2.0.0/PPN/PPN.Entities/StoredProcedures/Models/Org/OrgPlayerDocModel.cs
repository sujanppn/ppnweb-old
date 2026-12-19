using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.StoredProcedures.Models.Org
{
    public class OrgPlayerDocModel
    {
        public Int32? UserDocId { get; set; }
        public int OrgPlayerDocId { get; set; }
        public int DocumentTypeId { get; set; }
        public string DocumentTypeName { get; set; }
        public string DocName { get; set; }
        public string PhysicalDocumentName { get; set; }
        public string DocumentPath { get; set; }
        public string FileType { get; set; }
        public string ThumbImagePath { get; set; }
    }
}
