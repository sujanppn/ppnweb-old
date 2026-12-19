using PPN.Entities.Models.Organization;
using PPN.Entities.Models.User;
using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.Measurement
{
    public class UserBioMeasurement : Entity
    {
        public int BioMeasurementId { get; set; }
        public Nullable<int> UserId { get; set; }
        public Nullable<int> OrganizationId { get; set; }
        public Nullable<int> BioSubCategoryId { get; set; }
        public Nullable<DateTime> MeasurementDate { get; set; }
        public Nullable<decimal> Measurement { get; set; }
        public Nullable<int> MeasurementUnitId { get; set; }
        public Nullable<DateTime> NextMeasurementDate { get; set; }
        public Nullable<int> DeviceId { get; set; }
        public bool IsActive { get; set; }
        public Nullable<int> CreatedBy { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<int> DeletedBy { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }

        public virtual MeasurementUnit MeasurementUnit { get; set; }
        public virtual OrganizationInfo OrganizationInfo { get; set; }
        public virtual UserInfo UserInfo { get; set; }
    }
}
