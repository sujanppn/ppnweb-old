using PPN.Entities.StoredProcedures.Models.Lookup;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel
{

    public class BiometricInformationViewModel
    {
        public int BiometricInfoId { get; set; }
        public int BioMeasurementId { get; set; }
        public int BioMeasurementDetailsId { get; set; }
        public DateTime MeasurementDate { get; set; }
        public decimal? BodyWeight { get; set; }
        public int? Height { get; set; }
        public int? HeightFt { get; set; }
        public int? HeightIn { get; set; }
        public decimal? HeartRate { get; set; }
        public decimal? BloodPressureSystolic { get; set; }
        public decimal? BloodPressureDiastolic { get; set; }
        public string BloodPressure { get; set; }
        public int UserId { get; set; }
        public int? WeightUnitId { get; set; }
        public DateTime? BodyWeightMeasurementDate { get; set; }
        public DateTime? HeightMeasurementDate { get; set; }
        public DateTime? BloodPressureMeasurementDate { get; set; }
        public DateTime? HeartRateMeasurementDate { get; set; }
        public DateTime? bodyFatMeasurementDate { get; set; }
        public decimal? BodyFatPercentage { get; set; }
        public decimal? CommonBiometricAttribute { get; set; }
        public bool IsMonth { get; set; }
        public string DisplayDateTimeFormate
        {
            get
            {
                if (this.IsMonth == true)
                {
                    //return this.MeasurementDate.ToLocalTime().Day + " " + this.MeasurementDate.ToLocalTime().ToShortTimeString();
                    return this.MeasurementDate.ToLocalTime().Day.ToString();


                }
                //return this.MeasurementDate.ToLocalTime().Month + "/" + this.MeasurementDate.ToLocalTime().Day + " " + this.MeasurementDate.ToLocalTime().ToShortTimeString();
                return this.MeasurementDate.ToLocalTime().Month + "/" + this.MeasurementDate.ToLocalTime().Day.ToString();


            }
        }

    }

    public class BiometricInformationListViewModel
    {
        public int BiometricInfoId { get; set; }
        public DateTime MeasurementDate { get; set; }
        public decimal? BodyWeight { get; set; }
        public int? Height { get; set; }
        public int? HeightFt { get; set; }
        public int? HeightIn { get; set; }
        public decimal? HeartRate { get; set; }
        public decimal? BloodPressureSystolic { get; set; }
        public decimal? BloodPressureDiastolic { get; set; }
        public string BloodPressure { get; set; }
        public int UserId { get; set; }
        public int? WeightUnitId { get; set; }
        public decimal? BodyFatPercentage { get; set; }
        public decimal? CommonBiometricAttribute { get; set; }
        public string DisplayDateTimeFormate
        {
            get
            {
                return this.MeasurementDate.ToLocalTime().ToShortDateString() + " " + this.MeasurementDate.ToLocalTime().ToShortTimeString();
            }

        }


    }

    public class BiometricInformationPaginationViewModel
    {
        public List<BiometricInformationViewModel> BiometricInformationViewModel { get; set; }
        public Pagination Pagination { get; set; }
    }
    public class BioMeasurementPaginationViewModel
    {
        public List<BioMeasurementViewModel> BiometricInformationViewModelList { get; set; }
        public Pagination Pagination { get; set; }
    }

    //public class BioMeasuremeLastMeasurement
    //{
    //    public int BioMeasurementDetailsId { get; set; }
    //    public decimal? BioMeasurementValue { get; set; }
    //    public int BioMeasurementId { get; set; }
    //    public int BioCategoryId { get; set; }


    //}
    public class BioMeasurementViewModel
    {
        public int BioMeasurementId { get; set; }
        public int BioMeasurementDetailsId { get; set; }
        public string MeasurementName { get; set; }
        public int BioCategoryId { get; set; }
        public int MeasurementUnitId { get; set; }
        public DateTime MeasurementDate { get; set; }
        public decimal? BioMeasurementValue { get; set; }
        public string LookUpName { get; set; }
        public int? UserId { get; set; }
        public int? RequestingUserId { get; set; }
        public int? DisplayOrder { get; set; }
        public int? HeightFt { get; set; }
        public int? HeightIn { get; set; }
        public bool IsMonth { get; set; }
        public string DisplayDateTimeFormate
        {
            get
            {
                if (this.IsMonth == true)
                {
                    return this.MeasurementDate.ToLocalTime().Day + " " + this.MeasurementDate.ToLocalTime().ToShortTimeString();
                    //return this.MeasurementDate.ToLocalTime().Day.ToString();


                }
                return this.MeasurementDate.ToLocalTime().Month + "/" + this.MeasurementDate.ToLocalTime().Day + " " + this.MeasurementDate.ToLocalTime().ToShortTimeString();
                //return this.MeasurementDate.ToLocalTime().Month + "/" + this.MeasurementDate.ToLocalTime().Day.ToString();


            }
        }
        public List<BioMeasurementViewModel> BioMeasurementViewModelList { get; set; }

    }

    // By Vivek
    public class BioMeasurementPaginationViewModelFormatted
    {
        public List<BioMeasurementViewModelFormatted> BiometricInformationViewModelList { get; set; }
        public Pagination Pagination { get; set; }
    }
    public class BioMeasurementViewModelFormatted
    {
        public int BioMeasurementId { get; set; }
        public DateTime MeasurementDate { get; set; }
        public int UserId { get; set; }
        public int? DisplayOrder { get; set; }
        public List<UserBiometrics> UserBiometrics { get; set; }

    }
    public class UserBiometrics
    {
        public int BioMeasurementId { get; set; }
        public int BioMeasurementDetailsId { get; set; }
        public string MeasurementName { get; set; }
        public int BioCategoryId { get; set; }
        public int MeasurementUnitId { get; set; }
        public decimal? BioMeasurementValue { get; set; }
        public string LookUpName { get; set; }
        public DateTime MeasurementDate { get; set; }
        public string ShortName { get; set; }
    }


    public class BioMeasurementDetailsViewModel
    {
        public int BioMeasurementDetailsId { get; set; }
        public int BioMeasurementId { get; set; }

    }
}