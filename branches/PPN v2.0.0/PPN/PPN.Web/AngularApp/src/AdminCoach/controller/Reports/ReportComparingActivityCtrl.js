
(function (module) {

    module.controller('ReportComparingActivityCtrl', ['$scope', 'API', 'blockUI', '$http', function ($scope, API, blockUI, $http) {

        document.title = 'Comparison Report';

        var isMobNTab = window.global.isTabOrMobile;
        $scope.isMobNTab = false;

        if (isMobNTab) {
            $scope.isMobNTab = true;
        }

        var _orgId = 0;
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = parseInt(localStorage._OrgId);
        }

        var _seasonId = 0;
        if (localStorage._OrgSeasonId && localStorage._OrgSeasonId !== '0') {
            _seasonId = parseInt(localStorage._OrgSeasonId);
        }

        var downloadBlockUI = blockUI.instances.get('downloadBlockUI');

        //Add player slider
        
        $scope.addPlayer = {};
        $scope._lookupEvents = [];
        $scope._avtivityReportList = [];
        $scope.BasicInfo = [];

        $scope.selectedPlayerName = "";
        var _selectedPlayerUserId = "";
        
        var getPlayersDataSource = function () {
            
            var playersList = {
                dataSource: {
                    schema: {
                        data: function (data) {
                            var dataList = data["PlayersForEventLst"];
                            return dataList || [];
                        },
                        total: function (data) {
                            return data["Pagination"].TotalRecords || 0;
                        }
                    },
                    transport: {
                        read: function (e) {
                            var dir = "";
                            var field = "";
                            if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                field = e.data.sort[0].field;
                                dir = e.data.sort[0].dir;
                            }
                            var filterOptions = {};
                            filterOptions.SearchText = $scope.addPlayer.Name ? $scope.addPlayer.Name : '';
                            filterOptions.OrganizationId = _orgId;
                            filterOptions.Page = e.data.page,
                                filterOptions.PageSize = e.data.pageSize,
                                filterOptions.Dir = dir,
                                filterOptions.Field = field,
                                filterOptions.ShowAll = false,
                                API.getWithParams('/Scheduler/PlayersForEventGet', filterOptions).then(function (data) {
                                    e.success(data["Data"]);
                                });
                        }
                    },
                    pageSize: 20,
                    serverPaging: true,
                    serverSorting: true
                },
                rowTemplate: kendo.template($("#playerListTemplate").html()),
                sortable: true,
                pageable: {
                    pageSize: 20,
                    pageSizes: [20, 50, 100, 200],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                columns: [{
                    title: "Name",
                    field: "NameWithTeam",
                    width: "50%"
                },
                {
                    title: "Date Of Birth",
                    field: "BirthDate",
                    width: "10%"
                }, {
                    title: "Graduation Year",
                    field: "GraduationYear",
                    width: "12%"
                },
                {
                    title: "Position",
                    field: "PlayerPosition",
                    width: "10%"
                },
                {
                    title: "",
                    field: "",
                    width: "10%"
                }
                ],
            }
            return playersList;
        };

        var call = false;
        var callBackFunction = null;
       // var _HH = false;

        $scope._getPlayerListSlider = function () {
            
           
            $scope.addPlayer.Name = "";
            if (!call) {

                $scope.players_kOptions = getPlayersDataSource();
                call = true;

            } else {

                $scope.searchByPlayerName();

            }
            global.slideModalShow('#showOrgPlayerSlider', '.page-header', 'L');
            $scope._lookupEvents = [];
            $scope._avtivityReportList = [];
            $scope.BasicInfo = [];
        };

        $scope.showOrgPlayerSliderCloseBt = function () {
            global.slideModalShow('#showOrgPlayerSlider', '.page-header', 'L');
            $('#showOrgPlayerSlider.popupSlide').removeAttr('size');
        };

        $scope.showOrgPlayerSliderCompExp = function () {
            global.slideModalMinMax('#showOrgPlayerSlider', '.page-header');
        };

        $scope.searchByPlayerName = function () {
            var grid = $("#playersTemplateGrid").data("kendoGrid");
            grid.dataSource.page(1);
        }

        $scope.getUserDetails = function (item) {

            $scope.selectedPlayerName = item.Name;
            _selectedPlayerUserId = item.UserId;
            $scope.showOrgPlayerSliderCloseBt();
        };

        $scope.filter = {
            OrganizationId: _orgId,
            FromDate: moment().subtract(30, "days").format("MM/DD/YYYY"),
            ToDate: moment().format("MM/DD/YYYY"),
            TimeZoneIdentifier: global.userTimezoneOffset,
            EventTypeLookUpName: "program",
            EventMetaId: "",
            IsSurvey: false,
            NumOfRow: 10,
            SelectedActivity: [],
        };
       
        $scope._lookupActivity = [];
        $scope._lookupEvents = [];
        $scope._isFirstlookupEvents = true;


        $scope._avtivityReportList = [];

        $scope.getEventList = function () {

            $scope._lookupEvents = [];
            $scope._lookupActivity = [];
            $scope.filter.selectedActivity = '';
            $scope.filter.NumOfRow = 10;
            $scope._avtivityReportList = [];
            $scope.filter.UserId = _selectedPlayerUserId;
            $scope.filter.EventMetaId = "";
            $scope.filter.EventMetaId2 = "";


            
            API.getWithParams('/report/PlayerEventListForComparisonReport', $scope.filter, { ShowLoader: true }).then(function (data) {

                if (data.Data !== undefined && data.Data !== null) {
                    $scope._lookupEvents = data.Data;
                    $scope._isFirstlookupEvents = false;
                }

            }, function (res) {

            });

        };


        $scope.getActivityLookUP = function (item) {
            $scope._avtivityReportList = [];
            $scope.BasicInfo = [];

            $scope._lookupActivity = [];
            var programTpId = global.getMatchedPropertyByProperty($scope._lookupEvents, "EventMetaId", item, "PBTemplateId");

            if (programTpId > 0) {
                API.get('/activitybuilder/GetActivityListByPBTemplateId/' + programTpId, { ShowLoader: true }).then(function (data) {
                    $scope._lookupActivity = data.Data;
                });
            } else {

                alert('Program activity not assigned !');
            }

        };

        $scope._searchReports = function () {
            $scope._avtivityReportList = [];
            $scope.BasicInfo = [];

            var resultArray = global.getListWithIdsByCheckIsCheckedTrue($scope._lookupActivity);
            var filterModel = {
                OrganizationId: _orgId,
                ActivityId: resultArray.toString(),
                NumOfRow: $scope.filter.NumOfRow,
                EventMetaId: $scope.filter.EventMetaId,
                EventMetaId2: $scope.filter.EventMetaId2,
                UserId: _selectedPlayerUserId

            };

            API.getWithParams('/report/ActivityReportComparison', filterModel, { ShowLoader: true }).then(function (data) {

                if (data.Data !== undefined && data.Data !== null) {
                    $scope._avtivityReportList = data.Data;
                    $scope.BasicInfo = data["Data"]["activityComparisonBasicInfoForDisplay"];

                }

            }, function (res) {

            });

        };

        //function nWin() {
        //    //var w = window.open();
        //    //var html = $("#toNewWindow").html();

        //    //$(w.document.body).html(html);
        //    //w.print();

        //    var divToPrint = document.getElementById('toNewWindow');
        //    var htmlToPrint = '' +
        //        '<style type="text/css">' +
        //        'table th, th {' +
        //        'border: 1px solid #ddd;' +
        //        'text-align: left' +
        //        '}' +
        //        'table{' +
        //        ' border-collapse: collapse;' +
        //        'width: 100%;' +
        //        '}' +
        //        'th, td{' +
        //        'padding: 10px;' +
        //        'border: 1px solid #ddd;' +
        //        '}' +
        //        '</style>';
        //    htmlToPrint += divToPrint.outerHTML;
        //    newWin = window.open("");
        //    newWin.document.write(htmlToPrint);
        //    newWin.print();
        //    newWin.close();
        //};


        function PrintDiv() {
            var divToPrint = document.getElementById('toNewWindow'); 
            var popupWin = window.open('', '_blank');
            popupWin.document.open();
            popupWin.document.write('<html> <head><style>table{font-family: Roboto, "Helvetica Neue", Helvetica, Arial, sans-serif; width:100%;}table, th, td {border: 1px solid #e3e3e3;border-collapse: collapse;color: #4a4a4a;}th, td {padding: 10px;}th {text-align: left;} .activity-log-footer {position: absolute;bottom: 0; width: 100%;visibility:hidden;}}</style></head><body onload="window.print()"> ' + divToPrint.innerHTML + '   </html>');
            popupWin.document.close();
        }

        $scope.printReport = function () {
            PrintDiv(); // print issue in 'nWin' due to cache so new method  'PrintDiv' used
        };

        $scope.excelReportDownload = function () {
            var filename = $scope.selectedPlayerName + "_ActivityComparisonReport" + ".xlsx";
            downloadBlockUI.start('downloading....');
            var resultArray = global.getListWithIdsByCheckIsCheckedTrue($scope._lookupActivity);
            $http({
                method: 'GET',
                cache: false,
                url: apiURL + "/Report/DownloadExcel",
                params: {
                    OrganizationId: _orgId,
                    ActivityId: resultArray.toString(),
                    NumOfRow: $scope.filter.NumOfRow,
                    EventMetaId: $scope.filter.EventMetaId,
                    EventMetaId2: $scope.filter.EventMetaId2,
                    UserId: _selectedPlayerUserId
                },
                responseType: 'arraybuffer',
                headers: {
                    'Content-Type': 'application/json; charset=utf-8'
                }

            }).success(function (data, status) {
                var contentType = 'application/octet-stream';
                var success = false;
                try {

                    var blob = new Blob([data], { type: contentType });
                    if (navigator.msSaveBlob)
                        navigator.msSaveBlob(blob, filename);
                    else {
                        // Try using other saveBlob implementations, if available
                        var saveBlob = navigator.webkitSaveBlob || navigator.mozSaveBlob || navigator.saveBlob;
                        if (saveBlob === undefined) throw "Not supported";
                        saveBlob(blob, filename);
                    }
                    downloadBlockUI.stop();
                    success = true;
                } catch (ex) {
                    // console.log("Method failed with the following exception:");
                    // console.log(ex);
                    downloadBlockUI.stop();
                }

                if (!success) {
                    var urlCreator = window.URL || window.webkitURL || window.mozURL || window.msURL;
                    if (urlCreator) {
                        // Try to use a download link
                        var link = document.createElement('a');
                        if ('download' in link) {
                            // Try to simulate a click
                            try {
                                // Prepare a  URL
                                var blob = new Blob([data], { type: contentType });
                                var url = urlCreator.createObjectURL(blob);
                                link.setAttribute('href', url);
                                // Set the download attribute (Supported in Chrome 14+ / Firefox 20+)
                                link.setAttribute("download", filename);
                                // Simulate clicking the download link
                                var event = document.createEvent('MouseEvents');
                                event.initMouseEvent('click', true, true, window, 1, 0, 0, 0, 0, false, false, false, false, 0, null);
                                link.dispatchEvent(event);
                                success = true;
                                downloadBlockUI.stop();

                            } catch (ex) {
                                console.log("Download link method with simulated click failed with the following exception:");
                                console.log(ex);
                                downloadBlockUI.stop();
                            }
                        }

                        if (!success) {
                            // Fallback to window.location method
                            try {
                                // Use application/octet-stream when using window.location to force download                        
                                var blob = new Blob([data], { type: "application/octet-stream" });
                                var url = urlCreator.createObjectURL(blob);
                                window.location = url;
                                success = true;
                                downloadBlockUI.stop();
                            } catch (ex) {
                                console.log("Download link method with window.location failed with the following exception:");
                                console.log(ex);
                                downloadBlockUI.stop();
                            }
                        }

                    }
                }
                if (!success) {
                    // Fallback to window.open method
                    console.log("No methods worked for saving the arraybuffer, using last resort window.open");
                    window.open(baseURL, '_blank', '');
                    downloadBlockUI.stop();
                }

            }).error(function (data, status) {
                console.log("Request failed with status: " + status);
                downloadBlockUI.stop();

            });
        };

    }]);

})(angular.module('AdminCoachModuleSPA'));