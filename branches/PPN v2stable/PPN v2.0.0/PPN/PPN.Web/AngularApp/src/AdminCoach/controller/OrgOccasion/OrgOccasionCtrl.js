
(function (module) {

    module.controller('OrgOccasionCtrl', ['$scope', 'API', 'dialogService', 'localStorageService', 'alertService',
        function ($scope, API, dialogService, localStorageService, alertService) {

        window.document.title = "Organization Calendar";
        var _orgId = localStorageService.getOrgId();

        $scope._orgOccasionObj = {};
        $scope._orgOccasionList = [];
        $scope.occasionMonthList = [
            {
                Id: 1,
                Name: "January",
                ShortName: "Jan"
            },
            {
                Id: 2,
                Name: "February",
                ShortName: "Feb"
            },
            {
                Id: 3,
                Name: "March",
                ShortName: "Mar"
            },
            {
                Id: 4,
                Name: "April",
                ShortName: "Apr"
            },
            {
                Id: 5,
                Name: "May",
                ShortName: "May"
            },
            {
                Id: 6,
                Name: "June",
                ShortName: "Jun"
            },
            {
                Id: 7,
                Name: "July",
                ShortName: "Jul"
            },
            {
                Id: 8,
                Name: "August",
                ShortName: "Aug"
            },
            {
                Id: 9,
                Name: "September",
                ShortName: "Sep"
            },
            {
                Id: 10,
                Name: "October",
                ShortName: "Oct"
            },
            {
                Id: 11,
                Name: "November",
                ShortName: "Nov"
            },
            {
                Id: 12,
                Name: "December",
                ShortName: "Dec"
            }
        ];
        $scope.yearList = [];
        var curYear = parseInt(moment().format("YYYY"));
        
        $scope._filter = {
            Year: curYear
        }

        var initYearList = function () {
            var toYear = curYear + 5;
            var fromYear = curYear - 1;
            for (var i = fromYear; i < toYear; i++) {
                $scope.yearList.push({
                    Id: i,
                    Value: i
                })
            }
        }
        initYearList();

        var initOrgOccasionModel = function () {
            $scope._orgOccasion = {
                OrgOccasionId: null,
                OccasionName: "",
                StartDate: moment().format("MM/DD/YYYY"),
                EndDate: moment().format("MM/DD/YYYY"),
                IsHoliday: true,
                ColorCode: "#e6e7e8",
                Description: "",
                OrganizationId: _orgId
            };
        }
        
        var getOrgOccasionList = function () {
            var params = {
                StartDate: "01/01/" + $scope._filter.Year,
                EndDate: "12/31/" + + $scope._filter.Year,
                OrganizationId: _orgId,
                OccasionName: ""
            };
            API.getWithParams("/OrgOccasion/GetOrgOccasionList", params, { ShowLoader: true }).then(function (data) {
                if (data.Data) {
                    $scope._orgOccasionList = data.Data;
                }
            });
        }
        getOrgOccasionList();

        $scope.refreshOrgCalendar = function () {
            getOrgOccasionList();
        }

        $scope._orgOccasionListByMonth = function (monthNumber) {
            var list = [];
            for (var i = 0; i < $scope._orgOccasionList.length; i++) {
                if (parseInt(moment.utc($scope._orgOccasionList[i].StartDate).format("MM")) === monthNumber) {
                    list.push($scope._orgOccasionList[i]);
                }
            }
            return list;
        }
        
        $scope._addEditOrgOccasion = function (orgOccasion) {
            initOrgOccasionModel();
            if (orgOccasion) {
                $scope._orgOccasion = {
                    OrgOccasionId: orgOccasion.OrgOccasionId,
                    OccasionName: orgOccasion.OccasionName,
                    StartDate: orgOccasion.StartDate,
                    EndDate: orgOccasion.EndDate,
                    IsHoliday: orgOccasion.IsHoliday,
                    ColorCode: orgOccasion.ColorCode,
                    Description: orgOccasion.Description,
                    OrganizationId: _orgId
                };
            }

            global.slideModalShow('#orgOccasionSlider', '.page-header', 'S');
        }

        $scope._saveOrgOccasion = function () {
            API.post("/OrgOccasion/OrgOccasionUpdate", JSON.stringify($scope._orgOccasion)).then(function (data) {
                initOrgOccasionModel();
                getOrgOccasionList();
                global.slideModalShow('#orgOccasionSlider', '.page-header', 'S');
            });
        }

        $scope._deleteOrgOccasion = function (orgOccasionId) {
            if (!orgOccasionId || orgOccasionId === '0') {
                return;
            }
            dialogService.showDialog('Delete Confirmation', 'Do you want to delete this holiday?')
            .then(function () {
                API.delete("/OrgOccasion/OrgOccasionDelete/" + orgOccasionId).then(function (data) {
                    getOrgOccasionList();
                    global.slideModalShow('#orgOccasionSlider', '.page-header', 'S');
                    initOrgOccasionModel();
                });
            });
        }

        $scope.onStartDateChange = function () {
            if ($scope._orgOccasion.StartDate) {
                $scope._orgOccasion.EndDate = $scope._orgOccasion.StartDate;
            }
            
        }
                        
        $scope.orgOccasionSliderCloseBtn = function () {
            global.slideModalShow('#orgOccasionSlider', '.page-header', 'S');
            $('#orgOccasionSlider.popupSlide').removeAttr('size');
        };

        $scope.orgOccasionSliderCompExp = function () {
            global.slideModalMinMax('#orgOccasionSlider', '.page-header');
        };

        //copy holiday calendar
        $scope._copy = {
            FromYear: "",
            ToYear: ""
        };

        $scope._openCopyHolidaySlider = function () {
            global.slideModalShow('#copyOrgOccasionSlider', '.page-header', 'XS');
        }

        $scope.copyOrgOccasionSliderCloseBtn = function () {
            global.slideModalShow('#copyOrgOccasionSlider', '.page-header', 'XS');
            $('#copyOrgOccasionSlider.popupSlide').removeAttr('size');
        };

        $scope.copyOrgOccasionSliderCompExp = function () {
            global.slideModalMinMax('#copyOrgOccasionSlider', '.page-header');
        };

        $scope._copyOrgOccasionCalendar = function () {
            if (!$scope._copy.FromYear) {
                alertService.showDialog('Error', 'From year cannot be empty.');
            }
            else if (!$scope._copy.ToYear) {
                alertService.showDialog('Error', 'To year cannot be empty.');
            }
            else if ($scope._copy.FromYear === $scope._copy.ToYear) {
                alertService.showDialog('Error', 'Copy from and to year cannot be same.');
            }
            else {
                var model = {
                    OrganizationId: _orgId,
                    FromYear: $scope._copy.FromYear,
                    ToYear: $scope._copy.ToYear
                };
                API.post("/OrgOccasion/OrgOccasionCopy", JSON.stringify(model), { DefaultSuccessMessage: "Copy successful." }).then(function (data) {
                    if ($scope._filter.Year === $scope._copyToYear) {
                        getOrgOccasionList();
                    }
                    global.slideModalShow('#copyOrgOccasionSlider', '.page-header', 'S');
                });
            }
        }
                
    }]);

})(angular.module('AdminCoachModuleSPA'));