using PPN.Entities.Models.Sports;
using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.User
{
    public class Uniforms : Entity
    {
        public int UniformId { get; set; }
        public int SportsId { get; set; }
        public string UniformName { get; set; }
        public string UniformDesc { get; set; }
        public string SizeType { get; set; }
        public string LookupName { get; set; }
        public bool IsActive { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }

        public SportsType SportsType { get; set; }
    }
}
