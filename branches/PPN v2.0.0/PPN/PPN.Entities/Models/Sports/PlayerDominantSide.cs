using PPN.Entities.Models.User;
using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.Sports
{
    public class PlayerDominantSide:Entity
    {
        public int DominantSideId { get; set; }
        public int UserId { get; set; }
        public int DominantPlaceId { get; set; }
        public string DominantType { get; set; }
        public bool IsActive { get; set; }
        public Nullable<int> CreatedBy { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<int> DeletedBy { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }

        [ForeignKey("DominantPlaceId")]
        public virtual SportsDominantPlace SportsDominantPlace { get; set; }
        [ForeignKey("UserId")]
        public virtual UserInfo UserInfo { get; set; }
    }
}
