using System;
using Repository.Pattern.Ef6;
using System.Collections;
using PPN.Entities.Models.Sports;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;

namespace PPN.Entities.Models.Lookups
{
    public class Position : Entity
    {
        public int PositionId { get; set; }
        public string PositionName { get; set; }
        public bool IsActive { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
        public string ShortName{get;set;}
        public int SportsId{get;set;}
        public string PositionColor{get;set;}
        public string PositionIcon{get;set;}

        
        public  SportsType SportsType { get; set; }
    }
}
