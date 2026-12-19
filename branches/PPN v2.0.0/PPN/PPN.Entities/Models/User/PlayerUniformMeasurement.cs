using System;
using System.ComponentModel.DataAnnotations.Schema;
using Repository.Pattern.Ef6;
using System.Collections.Generic;

namespace PPN.Entities.Models.User
{
    public class UserUniformMeasurement : Entity
    {
        public int UserUniformId { get; set; }
        public int UserId { get; set; }
        public int UniformId { get; set; }
        public string SizeMeasurement { get; set; }
        public int CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }

        [ForeignKey("UniformId")]
        public virtual Uniforms Uniforms { get; set; }

    }

    public class UserUniformMeasurmentSaveMode
    {

        public List<UserUniformMeasurement> modelsList { get; set; }
        public int? UserId { get; set; }
        public int? SportsId { get; set; }
        public string JerseyNumber { get; set; }
    }

}
