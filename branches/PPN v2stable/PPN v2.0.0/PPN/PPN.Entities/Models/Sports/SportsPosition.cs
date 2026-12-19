using System;
using Repository.Pattern.Ef6;
using PPN.Entities.Models.Lookups;
using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;

namespace PPN.Entities.Models.Sports
{
    //public class SportsPosition:Entity
    //{
    //    [Display(Name = "Sports")]
    //    public int SportsId { get; set; }

    //    [Display(Name = "Position")]
    //    public int PositionId { get; set; }
    //    [NotMapped]
    //    public string SportsName 
    //    {
    //        get
    //        {
    //            if (SportsType != null)
    //                return this.SportsType.SportsName;
    //            else
    //                return string.Empty;
    //        } 
    //    }
    //    [NotMapped]
    //    public string PositionName
    //    {
    //        get
    //        {
    //            if (Position != null)
    //                return this.Position.PositionName;
    //            else
    //                return string.Empty;
    //        }
    //    }
    //    public string PositionColor { get; set; }
    //    public string PositionIcon { get; set; }
    //    public bool IsActive { get; set; }
    //    public Nullable<int> CreatedBy { get; set; }
    //    public Nullable<DateTime> CreatedDate { get; set; }
    //    public Nullable<int> UpdatedBy { get; set; }
    //    public Nullable<DateTime> UpdatedDate { get; set; }
    //    public Nullable<int> DeletedBy { get; set; }
    //    public Nullable<DateTime> DeletedDate { get; set; }
    //    [ForeignKey("SportsId")]
    //    public virtual SportsType SportsType { get; set; }
    //    [ForeignKey("PositionId")]
    //    public virtual Position Position { get; set; }
    //}
}
