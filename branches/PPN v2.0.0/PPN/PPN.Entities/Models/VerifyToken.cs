using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models
{
    public class VerifyToken:Entity
    {
        public int TokenId { get; set; }
        public int? UserId { get; set; }
        public Guid TokenCode { get; set; }
        public int? TokenType { get; set; }
        public bool IsActive { get; set; }
        public DateTime IssuedDate { get; set; }
        public DateTime ExpiredDate { get; set; }
        public DateTime CreatedDate { get; set; }
    }
}
