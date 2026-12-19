
(function (module) {

    module.controller('OrgStationCtrl', ['$scope', 'API', 'dialogService', 'localStorageService', '$upload', 'FileReaderJS', 'alertService',
    function ($scope, API, dialogService, localStorageService, $upload, FileReaderJS, alertService) {

        //window.document.title = "Org Stations";
        var _orgId = localStorageService.getOrgId();
        var _currentOrg = localStorageService.getCurrentOrg();
        $scope._currentOrgName = _currentOrg ? _currentOrg.OrganizationName : "";

        $scope._orgStationObj = {};
        $scope._orgStationList = [];
        $scope._searchStation = "";
        $scope._selectedLocation = {};

        var initOrgStationModel = function () {
            $scope._orgStationObj = {
                StationId: 0,
                StationName: "",
                LocationId: null,
                StationTypeId: null,
                OpeningHour: "06:00 AM",
                ClosingHour: "06:00 PM",
                StationTimeZone: "Central Standard Time",
                FeePerThirtyMinutes: 0,
                Description: "",
                ImageFile: "",
                StationImageRemove: false,
                IsActive: true,
                IsPublic: false,
                OrganizationId: _orgId
            };
        }
        initOrgStationModel();

        $scope._locationList = [];
        $scope._filterByLocationId = "";
        var loadStationGrid = false;

        var getLocationList = function (locationId) {
            API.get("/Location/GetLocations/" + _orgId).then(function (data) {
                if (data.Data) {
                    $scope._locationList = data.Data;
                    if (locationId) {
                        $scope._selectedLocation = global.getMatchedPropertyByProperty($scope._locationList, 'LocationId', locationId, null);
                    }
                }
            });
        }

        var initOrgStationGrid = function () {
            $scope.orgStationGrid_kOptions = {
                dataSource: {
                    schema: {
                        data: function (data) {
                            $scope._orgStationList = data['Stations'];
                            return data['Stations'];
                        },
                        total: function (data) {
                            return data.Pagination.TotalRecords || 0;
                        }
                    },
                    transport: {
                        read: function (e) {
                            
                            if (!loadStationGrid) {
                                e.success({ Stations: [], Pagination: { TotalRecords: 0 } });
                                return;
                            }

                            var dir = "";
                            var field = "";

                            if (e.data.sort && e.data.sort[0]) {
                                field = e.data.sort[0].field;
                                dir = e.data.sort[0].dir;
                            }

                            var params = {
                                Page: e.data.page,
                                PageSize: e.data.pageSize,
                                OrganizationId: _orgId,
                                Field: field,
                                Dir: dir,
                                LocationId: $scope._filterByLocationId || 0,
                                SearchText: $scope._searchStation || ""
                            };

                            API.getWithParams("/Station/GetStationList", params).then(function (data) {
                                e.success(data.Data);
                            });

                        }
                    },
                    serverPaging: true,
                    serverSorting: false
                },
                pageable: {
                    pageSize: 50,
                    pageSizes: [50, 100],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                sortable: true,
                columns: [
                    { field: "StationName", title: "Activity Area", width: 200 },
                    { field: "StationTypeName", title: "Activity Area Type", width: 120 },
                    { field: "OpeningHour", title: "Hours Open", width: 120 },
                    { field: "FeePerThirtyMinutes", title: "Fee (per 30 mins)", width: 100 },
                    { field: "Location", title: "Location", width: 250 },
                    { field: "IsActive", title: "Active", width: 40 },
                    { field: "", title: "Action", width: 150 }
                ],
                rowTemplate: kendo.template($("#orgStationGrid_RowTemplate").html())
            };
        }
        initOrgStationGrid();

        var refreshGrid = function () {
            try {
                $scope.orgStationGrid.dataSource.read();
            } catch (e) { }
        }

        $scope._stationSearch = function () {
            refreshGrid();
        }

        $scope._stationTypeList = [];
        var getStationTypeList = function () {
            API.get("/Station/GetStationTypeSelectList").then(function (data) {
                if (data.Data) {
                    $scope._stationTypeList = data.Data;
                }
            });
        }
        getStationTypeList();

        $scope._addEditOrgStation = function (stationId, locationId) {
            initOrgStationModel();

            if (!locationId && !stationId) {
                alertService.showDialog("Warning", "Location is not selected. Please select a location first.");
                return;
            }

            if (stationId > 0) {
                //angular.copy(station, $scope._orgStationObj);
                API.get("/Station/GetStationDetail?stationId=" + stationId).then(function (data) {
                    $scope._orgStationObj = data.Data;
                    $scope.stationImgSrc = $scope._orgStationObj.ImagePath;
                    $scope._orgStationObj.IsPublic = $scope._orgStationObj.IsPublic ? $scope._orgStationObj.IsPublic : false;
                    global.slideModalShow('#orgStationFormSlider', '.page-header', 'S');
                });
            }
            else {
                initStationImage();
                if (locationId > 0) {
                    var location = global.getMatchedPropertyByProperty($scope._locationList, "LocationId", locationId, null);
                    
                    $scope._orgStationObj.LocationId = locationId;
                    $scope._orgStationObj.OpeningHour = location.OpeningHour;
                    $scope._orgStationObj.ClosingHour = location.ClosingHour;
                    $scope._orgStationObj.StationTimeZone = location.TimeZone;
                    $scope._orgStationObj.Location = location.DisplayLocationName;
                    $scope._selectedLocation = location;
                }
                else {
                    $scope._orgStationObj.OpeningHour = "08:00 AM";
                    $scope._orgStationObj.ClosingHour = "08:00 PM";
                    $scope._orgStationObj.StationTimeZone = "Central Standard Time";
                }
                global.slideModalShow('#orgStationFormSlider', '.page-header', 'S');
            }
            
        }

        $scope._saveOrgStation = function () {
            if (!!$scope.stationImgSrc && $scope.stationImgSrc.indexOf('base64') > -1) {
                $scope._orgStationObj.ImageFile = $scope.stationImgSrc.substring($scope.stationImgSrc.indexOf('base64') + 7);
            }
            else {
                $scope._orgStationObj.ImageFile = "";
            }
            // Set true in case of Remove or Replace
            $scope._orgStationObj.StationImageRemove = $scope.stationImgRemove;

            var saveObj = {
                StationId: $scope._orgStationObj.StationId || 0,
                StationName: $scope._orgStationObj.StationName,
                LocationId: $scope._orgStationObj.LocationId || null,
                StationTypeId: $scope._orgStationObj.StationTypeId || null,
                OpeningHour: $scope._orgStationObj.OpeningHour,
                ClosingHour: $scope._orgStationObj.ClosingHour,
                StationTimeZone: $scope._orgStationObj.StationTimeZone,
                FeePerThirtyMinutes: $scope._orgStationObj.FeePerThirtyMinutes,
                Description: $scope._orgStationObj.Description,
                ImageFile: $scope._orgStationObj.ImageFile,
                StationImageRemove: $scope._orgStationObj.StationImageRemove || false,
                IsActive: $scope._orgStationObj.IsActive,
                IsPublic: $scope._orgStationObj.IsPublic,
                OrganizationId: _orgId
            }

            //return;
            API.post("/Station/StationSubmit", JSON.stringify(saveObj)).then(function (data) {
                refreshGrid();
                initOrgStationModel();
                resetStationImage();
                global.slideModalShow('#orgStationFormSlider', '.page-header', 'S');
                if (callbackLocationList) {
                    callbackLocationList();
                }
            });
        }

        $scope._deleteOrgStation = function (stationId) {
            
            dialogService.showDialog('Delete Confirmation', 'Do you want to delete this station?')
            .then(function () {
                API.delete("/Station/DeleteStation/" + stationId).then(function (data) {
                    refreshGrid();
                    if (callbackLocationList) {
                        callbackLocationList();
                    }
                });
            });
        }
        
        $scope._timezonList = [];
        var getTimezoneList = function () {
            API.get("/CommonLookup/GetGeneralLookupJSON/PPNTIMEZONE").then(function (data) {
                if (data && data.PPNTIMEZONE) {
                    $scope._timezonList = data["PPNTIMEZONE"];
                }                
            });
        }
        getTimezoneList();
        var locationCallback = function (locationId) {
            getLocationList();
            $scope._filterByLocationId = locationId;
            $scope._stationSearch();
            //$scope._orgStationObj.LocationId = locationId;
        }
        $scope.addLocation = function () {
            $scope.$broadcast('openLocationEntrySlider', {}, locationCallback);
        }

        //open station list slider
        var callbackLocationList;

        $scope.$on("openStationListSlider", function (e, params, callback) {
            loadStationGrid = true;
            if (callback) {
                callbackLocationList = callback;
            }
            
            getLocationList(params.LocationId);
            $scope._filterByLocationId = params.LocationId;
            refreshGrid();
            global.slideModalShow('#stationListSlider', '.page-header', 'F');
        });

        $scope.stationListSliderCompExp = function () {
            global.slideModalMinMax('#stationListSlider', '.page-header', 'F');
        };

        $scope.stationListSliderCloseBtn = function () {
            global.slideModalShow('#stationListSlider', '.page-header', 'F');
        };

        // Station Image
        $scope.openStationImageSlider = function () {
            $scope.selectedStationImg = '';
            $scope.croppedStationImg.StationImg = ' ';
            global.slideModalShow('#uploadStationImageSlider', '.page-header', 'S');
            $("#StationImageUploadField").replaceWith($("#StationImageUploadField").val('').clone(true));
        };

        $scope.uploadStationImageSliderCompExp = function () {
            global.slideModalMinMax('#uploadStationImageSlider', '.page-header', 'S');
        };

        $scope.uploadStationImageSliderCloseBtn = function () {
            global.slideModalShow('#uploadStationImageSlider', '.page-header', 'S');
        };

        var initStationImage = function () {
            $scope.croppedStationImg = { StationImg: '' };
            $scope.selectedStationImg = '';
            $scope.stationImgSrc = "";
            $scope.stationImgRemove = false;
        }
        initStationImage();

        $scope.uploadStationImage = function () {
            if ($scope.croppedStationImg.StationImg != '') {
                $scope.stationImgSrc = $scope.croppedStationImg.StationImg;
                global.slideModalShow('#uploadStationImageSlider', '.page-header', 'S');
                $('#uploadStationImageSlider.popupSlide').attr('size', '');
            }
        }
        $('input[type=file]#StationImageUploadField').on('change', function (evt) {
            var file = evt.currentTarget.files[0];
            if (window.FileReader) {
                var reader = new FileReader();
                reader.onload = function (evt) {
                    $scope.$apply(function ($scope) {
                        $scope.selectedStationImg = evt.target.result;
                    });
                };
                reader.readAsDataURL(file);
            }
            else {
                //For safari and lower browsers
                FileReaderJS.convertToBase64String($upload, file, $scope, 'selectedStationImg');
            }
        });
        var resetStationImage = function () {
            $scope.croppedStationImg = { StationImg: '' };
            $scope.selectedStationImg = '';
            $scope.stationImgSrc = "";
            $scope.stationImgRemove = false;
        }
        $scope.removeStationImage = function () {
            $scope.croppedStationImg = { StationImg: '' };
            $scope.selectedStationImg = '';
            $scope.stationImgSrc = "";
            $scope.stationImgRemove = true;
        }

        $scope.orgStationFormSliderCloseBtn = function () {
            global.slideModalShow('#orgStationFormSlider', '.page-header', 'S');
            $('#orgStationFormSlider.popupSlide').removeAttr('size');
        };

        $scope.orgStationFormSliderCompExp = function () {
            global.slideModalMinMax('#orgStationFormSlider', '.page-header');
        };
                
    }]);

})(angular.module('AdminCoachModuleSPA'));