using PPN.Entities.Models.Measurement;
using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities
{
    public class BioMeasurement : Entity
    {
        public int BioMeasurementId { get; set; }
       public DateTime MeasurementDate { get; set; }
        public int UserId { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
        //[ForeignKey("BioCategoryId")]
        //public virtual BioCategory BioCategory { get; set; }

    }

}
