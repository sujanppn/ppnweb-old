using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.User
{

    public class BioMeasurementDetails : Entity
    {
        public BioMeasurementDetails()
        {
            this.BioMeasurement = new BioMeasurement();
        }
        public BioMeasurementDetails(BioMeasurement bioMeasurement)
        {
            this.BioMeasurement = bioMeasurement;
        }
        public int BioMeasurementDetailId { get; set; }
        public int BioMeasurementId { get; set; }
        public decimal? MeasurementValue { get; set; }
        public int? MeasurementUnitId { get; set; }
        public int BioCategoryId { get; set; }

        [ForeignKey("BioMeasurementId")]
        public virtual BioMeasurement BioMeasurement { get; set; }
    }
}
