
(function (module) {

    module.controller('ReportInjuryCtrl', ['$scope', 'API', '$compile', '$window', '$location',
        function ($scope, API, $compile, $window, $location) {

            var _orgId = 0;

            if (localStorage._OrgId) {
                _orgId = localStorage._OrgId;
            }

            $scope.currentNotes = "";

            var urlData = {};
            var isPrintReportSection = false;

            var todayDate = moment().format('MM/DD/YYYY')
            $scope.filterInjuryModel = {
                IsInjuredOnly: false,
                FromDate: todayDate,
                ToDate: todayDate,
                TeamOrGroupId: ""
            };
            $scope._listInjuryData = [];         
            $scope.filterOptions = {};

            $scope.defaultUserImage = profileImg = baseURL + "/Content/assets/images/ppn/user.jpg";
            var init = function () {

                urlData = $location.search();
                if (window.location.href.indexOf('injuryReportprint') > -1) {
                    isPrintReportSection = true;
                }

                if (isPrintReportSection) {

                    var filterOptions = {
                        OrganizationId: _orgId,
                        PageNumber: urlData.PN,
                        PageSize: urlData.PS,
                        Field: urlData.F ? urlData.F : "",
                        FromDate: urlData.FDate,
                        ToDate: urlData.TDate,
                        IsInjuredOnly: urlData.IsIO,
                        UserTimezone: global.userTimezoneOffset,
                        OrgSeasonTeamId: null,
                        ShowAll: 0,
                        OrgGroupId: null
                    };

                    if (urlData.TID) {
                        var tg = urlData.TID.split(":");
                        if (tg[1] === "T") {
                            filterOptions.OrgSeasonTeamId = tg[0];
                        }
                        else if (tg[1] === "G") {
                            filterOptions.OrgGroupId = tg[0];
                        }
                    }

                    API.getWithParams('/report/AvailabilityReportGet', filterOptions, true).then(function (data) {
                        if (data !== undefined && data !== null) {
                            $scope._listInjuryData = data["Data"]["AvailabilityReport"];
                        }

                    }, function (err) {
                        console.log(err);

                    });
                }

            }; init();

            if (isPrintReportSection) {
                setTimeout(function () {
                    window.print();
                }, 3000);
            }
            var evtE;


            if (!isPrintReportSection) {
                $scope.rptInjuryGridOptions = {
                    //  toolbar: ["excel"],
                    excel: {
                        fileName: "Status Report.xlsx",
                        allPages: true
                    },
                    dataSource: {
                        schema: {
                            data: function (data) {
                                return data["AvailabilityReport"] || [];
                            },
                            total: function (data) {
                                return data["Pagination"].TotalRecords || 0;
                            }
                        },
                        transport: {
                            read: function (e) {

                                var dir = "asc";
                                var field = "";
                                if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                    field = e.data.sort[0].field;
                                    dir = e.data.sort[0].dir;
                                }

                                $scope.filterOptions = {
                                    OrganizationId: _orgId,
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    SortBy: field,
                                    SortOrder: dir,
                                    IsInjuredOnly: $scope.filterInjuryModel.IsInjuredOnly,
                                    FromDate: $scope.filterInjuryModel.FromDate,
                                    ToDate: $scope.filterInjuryModel.ToDate,
                                    UserTimezone: global.userTimezoneOffset,
                                    OrgSeasonTeamId: null,
                                    ShowAll: 0,
                                    OrgGroupId: null
                                };

                                if ($scope.filterInjuryModel.TeamOrGroupId) {
                                    var tg = $scope.filterInjuryModel.TeamOrGroupId.split(":");
                                    if (tg[1] === "T") {
                                        $scope.filterOptions.OrgSeasonTeamId = tg[0];
                                    }
                                    else if (tg[1] === "G") {
                                        $scope.filterOptions.OrgGroupId = tg[0];
                                    }
                                }

                                API.getWithParams('/report/AvailabilityReportGet', $scope.filterOptions, true).then(function (data) {
                                    if (data !== undefined && data !== null) {
                                        e.success(data["Data"]);
                                    }
                                    else {
                                        e.success({ "Pagination": { TotalRecords: 0 }, "AvailabilityReport": [] });
                                    }

                                }, function (err) {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "AvailabilityReport": [] });
                                });
                            }
                        },
                        pageSize: 25,
                        serverPaging: true,
                        serverSorting: true,
                        sort: ({ field: "UserFullName", dir: "asc" })
                    },
                    excelExport: function (e) {

                        var sheet = e.workbook.sheets[0];
                        for (var i = 0; i < sheet.rows.length; i++) {
                            // sheet.rows[i].cells.reverse();
                            for (var ci = 0; ci < sheet.rows[i].cells.length; ci++) {
                                sheet.rows[i].cells[ci].hAlign = "right";
                            }
                        }
                    },
                    rowTemplate: kendo.template($("#rptInjuryRowTemplate").html()),
                    sortable: true,
                    pageable: {
                        pageSize: 25,
                        pageSizes: [25, 50, 75, 100],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    columns: [
                    {
                        title: "Player Name",
                        field: "UserFullName",
                        width: 200
                    },
                    {
                        title: "Availability",
                        field: "AvailState",
                        width: 80
                    },
                    {
                        title: "Injured Status",
                        field: "InjuredStatusName",
                        width: 100
                    },
                    {
                        title: "Injured Type",
                        field: "InjuredTypeName",
                        width: 100
                    },
                    {
                        title: "Reported Date",
                        field: "UnavailableFrom",
                        width: 100
                    },
                    {
                        title: "Exp. Return Date",
                        field: "UnavailableTo",
                        width: 100
                    },
                    {
                        title: "Reported By",
                        field: "CreatedByName",
                        width: 100
                    },
                    {
                        title: "Notes",
                        field: "Remarks",
                        width: 200
                    }]
                };
            }

            $scope.readDate = function () {
                var grid = $("#rptInjuryGrid").data("kendoGrid");
                grid.dataSource.page(1);
            };

            $scope.excelRpt = function (e) {
                var grid = $("#rptInjuryGrid").data("kendoGrid");
                grid.saveAsExcel();
            };

            $scope.printReport = function () {
                window.open(baseURL + '/admin-c#/injuryReportprint?'
                    + 'PN=' + $scope.filterOptions.PageNumber
                    + '&PS=' + $scope.filterOptions.PageSize
                    + '&D=' + $scope.filterOptions.Dir
                    + '&F=' + $scope.filterOptions.Field
                    + '&IsIO=' + $scope.filterOptions.IsInjuredOnly
                    + '&FDate=' + $scope.filterOptions.FromDate
                    + '&TDate=' + $scope.filterOptions.ToDate
                    + '&TID=' + ($scope.filterOptions.OrgSeasonTeamId ? ($scope.filterOptions.OrgSeasonTeamId.toString() + ":T") : $scope.filterOptions.OrgGroupId ? ($scope.filterOptions.OrgGroupId.toString() + ":G") : "")
                    ,'_blank');
            };

            $scope.viewNoteStatus = function (item) {
                $scope.currentNotes = item.Remarks;
                global.slideModalShow('#PlayerStatusNoteSlider', '.page-header', 'S');
            };

            $scope.PlayerStatusNoteSliderCloseBtn = function () {
                global.slideModalShow('#PlayerStatusNoteSlider', '.page-header');
                $('#PlayerStatusNoteSlider.popupSlide').attr('size', '');
            };

            $scope.teamAndGroupLookup = [];
            var getActiveSeasonTeamList = function () {
                API.get("/Organization/GetOrgActiveSeasonTeams/" + _orgId).then(function (data) {
                    if (data.Data) {
                        for (var i = 0; i < data.Data.length; i++) {
                            $scope.teamAndGroupLookup.push({
                                Id: data.Data[i].Id + ":T",
                                Value: data.Data[i].Value,
                                Type: "Team"
                            });
                        }
                    }
                });
            }
            getActiveSeasonTeamList();

            var getOrgGroupList = function () {
                var filterOptions = {
                    OrganizationId: _orgId,
                    PageNumber: 1,
                    PageSize: 100,
                    Dir: "asc",
                    Field: "Name",
                    ShowAll: 1,
                    SearchText: ""
                };

                API.getWithParams('/organization/GetOrgGroup', filterOptions, true).then(function (data) {
                    if (data.Data) {
                        var groups = data.Data.Groups;
                        for (var i = 0; i < groups.length; i++) {
                            $scope.teamAndGroupLookup.push({
                                Id: groups[i].OrgGroupId + ":G",
                                Value: groups[i].Name,
                                Type: "Group"
                            });
                        }
                    }
                });
            }

            getOrgGroupList();

        }]);

})(angular.module('AdminCoachModuleSPA'));