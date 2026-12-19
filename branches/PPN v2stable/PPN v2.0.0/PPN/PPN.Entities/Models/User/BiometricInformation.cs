using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.User
{
    public class BiometricInformation : Entity
    {

        public int BiometricInfoId { get; set; }
        public DateTime MeasurementDate { get; set; }
        public decimal? BodyWeight { get; set; }
        public int? Height { get; set; }
        public decimal? HeartRate { get; set; }
        public decimal? BloodPressureSystolic { get; set; }
        public decimal? BloodPressureDiastolic { get; set; }
        public decimal? BodyFatPercentage { get; set; }
        public int UserId { get; set; }
        public int? WeightUnitId { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }


    }
}
