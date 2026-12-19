using System;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Sports
{
    public class SportsType : Entity
    {
        public int SportsId {get;set;}
        public string DefSportsId {get;set;}
        public string SportsName {get;set;}
        public string SportsIcon { get; set; }
        public bool IsActive {get;set;}
        public Nullable<int> CreatedBy {get;set;}
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy {get;set;}
        public Nullable<DateTime> UpdatedDate {get;set;}
        public Nullable<int> DeletedBy {get;set;}
        public Nullable<DateTime> DeletedDate {get;set;}

        public bool EnableForProgram { get; set; }

       
        
    }
}
