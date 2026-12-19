using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.User
{
    public class Bhag : Entity
   {
       public int BhagId { get; set; }
       public string BhagName { get; set; }
       public int UserId { get; set; }
       public Int16 CompletionYearTarget { get; set; }
       public string Status { get; set; }
       public int CreatedBy { get; set; }
       public DateTime? CreatedDate{ get; set; }
       public DateTime? UpdatedDate { get; set; }
       public DateTime? DeletedDate { get; set; }
   }
}
