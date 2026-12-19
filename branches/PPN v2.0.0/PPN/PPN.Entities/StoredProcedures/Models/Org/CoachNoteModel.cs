using System;
using System.Collections.Generic;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Org
{
    public class CoachNoteModel
    {
        public string Note { get; set; }
        public string CreatedDate { get; set; }
        public int CoachNoteId { get; set; }
    }

    public class CoachNoteModelPagination
    {
        public List<CoachNoteModel> Notes { get; set; }
        public Pagination Pagination { get; set; }
    }
}
