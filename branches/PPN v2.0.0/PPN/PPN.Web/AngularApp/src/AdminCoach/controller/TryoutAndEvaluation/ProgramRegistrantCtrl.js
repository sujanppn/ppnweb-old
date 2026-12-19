
(function (module) {

    module.controller('ProgramRegistrantCtrl', ['$scope', 'API', 'dialogService', '$location', 'blockUI', '$timeout', '$rootScope',
        function ($scope, API, dialogService, $location, blockUI, $timeout, $rootScope) {

            var str = window.location.href;
            var n = str.indexOf("evaluation");

            if (n < 0) {
                $scope.isOtherModule = true;
            }

            if (n > 0) {
                $scope.isTryOutModule = true;
            }

            var _orgId = 0;
            var _orgSportsId = 0;
            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                _orgId = localStorage['_OrgId'];
            }

            if (localStorage['_OrgSportsId'] && localStorage['_OrgSportsId'] !== '0') {
                _orgSportsId = localStorage['_OrgSportsId'];
            }

            var eventMetaID = 0
            $scope.tryoutTitle = '';
            $scope.TryoutData;
            $scope.isAllInviteesClicked = false;

            $scope.playerTotalCount = null;

            $scope.selectedFilters = [];
            var hasProgramTemplate = true;
            $scope.showAllInviteesTryout = false;
            $scope.hasAttendedFlag = false;
            var playerGridColumns = [];

            var initPlayerGridColumns = function () {
                playerGridColumns = [
                    { field: "FullName", title: "Name", width: 220 },
                    { field: "TryOutNumber", title: "Tryout No.", width: 120 },
                    { field: "Age", title: "Age", width: 100 },
                    { field: "PlayingCategoryName", title: "Play Category", width: 300 },
                    { field: "GraduationYear", title: "Graduation", width: 180 },
                    { field: "PositionName", title: "Position", width: 180 },
                    { field: "otherPosition", title: "Other Position", width: 180 },
                    { field: "SeasonTeamName", title: "Team", width: 200 },
                    { field: "Ratings", title: "Rating", width: 100 },
                    { field: "ContractStatus", title: "Contract Status", width: 150 },
                    { field: "HasAttended", title: "Attend", width: 150 }
                ];
            }
            initPlayerGridColumns();

            var tempArry = [{ Id: 0, Value: 'None', }]

            var getPositionList = function () {
                API.get("/SportsType/GetSportPositions/" + _orgSportsId).then(function (data) {
                    $scope.positionList = data;
                });
            }; getPositionList();

            var tempFilterArray = [];
            var searchText = "";
            var playerTotal = 0;

            $scope.search = {
                SearchName: '',
                PlayerAgeFrom: '',
                PlayerAgeTo: '',
                GraduationFrom: '',
                GraduationTo: ''
            };


            $scope.$on('openRegistrantPage', function (event, data) {

                eventMetaID = '';
                $scope.tryoutTitle = '';
                $scope.TryoutDate = ''

                eventMetaID = data.EventMetaId;
                $scope.tryoutTitle = data.Title;
                $scope.TryoutDate = data.TryoutDate;
                checkProgramTemplate();

                $scope.OpenRegistrantPageSlider();

            });

            $scope.$on('closeRegistrantPage', function (event, data) {
                $scope.RegistrantPageSliderClose();
            });

            $scope.exportToExcel = function () {
                generateExcelForTryoutPlayerData($scope.TryoutPlayers);
            }

            var generateExcelForTryoutPlayerData = function (tryoutData) {
                // column header

                var columns = [];
                for (var i = 0; i < playerGridColumns.length; i++) {
                    columns.push({
                        title: playerGridColumns[i].title,
                        dataKey: playerGridColumns[i].id,
                        autoWidth: true
                    });
                }

                // tryout player data
                var rows = [];
                var row = null;
                var dt = null;

                row = {};
                row.cells = [];
                for (var i = 0; i < columns.length; i++) {
                    row.cells.push({ value: columns[i].title, background: "#F3F3F3" });
                }
                rows.push(row);

                for (var i = 0; i < tryoutData.length; i++) {

                    row = {};
                    row.cells = [];

                    var teamStr = "";

                    teamStr = (tryoutData[i].LatestPositionName) ? tryoutData[i].SeasonTeamName + "(" + tryoutData[i].LatestPositionName + ")" : tryoutData[i].SeasonTeamName;

                    row.cells.push({ value: tryoutData[i].FullName });
                    row.cells.push({ value: (tryoutData[i].TryOutNumber) });
                    row.cells.push({ value: (tryoutData[i].Age) });
                    row.cells.push({ value: (tryoutData[i].PlayingCategoryName) });
                    row.cells.push({ value: (tryoutData[i].GraduationYear) });
                    row.cells.push({ value: (tryoutData[i].PositionName) });
                    row.cells.push({ value: (tryoutData[i].otherPosition) });
                    row.cells.push({ value: teamStr });
                    row.cells.push({ value: (tryoutData[i].Ratings) });
                    row.cells.push({ value: (tryoutData[i].ContractStatusName) });
                    row.cells.push({ value: (tryoutData[i].HasAttended) });

                    //finally push in rows in plugins's desired format
                    rows.push(row);
                }

                var workbook = new kendo.ooxml.Workbook({
                    sheets: [
                        {
                            freezePane: {
                                rowSplit: 1
                            },
                            columns: columns,
                            title: $scope.tryoutTitle,
                            rows: rows
                        }
                    ]
                });

                kendo.saveAs({
                    dataURI: workbook.toDataURL(),
                    fileName: $scope.tryoutTitle + ".xlsx"
                });

            };


            $scope.AddSelect = function (opts) {
                var match = $scope.selectedFilters.indexOf(opts);

                if (match == -1) {
                    $scope.selectedFilters.push(opts);
                    tempFilterArray.push(opts.Id);
                    // reloadRegistrantGrid();
                } else {
                    $scope.selectedFilters.splice(match, 1);
                    removeA(tempFilterArray, opts.Id);

                }

                $scope.reloadPlayerGrid();
            }

            var filterOptions;

            $scope.registrantGridOptions = {
                dataSource: {
                    schema: {
                        data: function (data) {
                            return data["TryoutPlayers"] || [];
                        },
                        total: function (data) {
                            return data["Pagination"].TotalRecords || [];
                        }
                    },
                    transport: {
                        read: function (e) {

                            if (eventMetaID && eventMetaID != 0 && typeof eventMetaID != 'undefined') {

                                var sortOrder = "";
                                var sortField = "";
                                if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                    sortField = e.data.sort[0].field;
                                    sortOrder = e.data.sort[0].dir;
                                }

                                if ($scope.isAllInviteesClicked == true && $scope.showAllInviteesTryout == false) {
                                    e.data.pageSize = 20;
                                    e.data.page = 1;
                                }

                                filterOptions = {
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    Field: sortField,
                                    Direction: sortOrder,
                                    EventMetaId: eventMetaID,
                                    PositionIdList: tempFilterArray.toString(),
                                    OwnerOrganizationId: _orgId,
                                    SearchText: $scope.search.SearchName,
                                    AllInvitees: $scope.showAllInviteesTryout,
                                    PlayerAgeFrom: $scope.search.PlayerAgeFrom,
                                    PlayerAgeTo: $scope.search.PlayerAgeTo,
                                    GraduationFrom: $scope.search.GraduationFrom,
                                    GraduationTo: $scope.search.GraduationTo
                                };

                                API.getWithParams('/scheduler/TryoutPlayerGet', filterOptions, { ShowLoader: true }).then(function (data) {
                                    data = data.Data;
                                    if (data !== undefined && data !== null) {
                                        $scope.TryoutPlayers = data.TryoutPlayers;
                                        playerTotal = data["Pagination"].TotalRecords;

                                        $scope.playerTotalCount = data["Pagination"].TotalRecords;
                                        e.success(data);

                                    }
                                    else {

                                        playerTotal = 0;
                                        e.success({ "Pagination": { TotalRecords: 0 }, "TryoutPlayers": [] });
                                    }
                                }, function (res) {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "TryoutPlayers": [] });
                                });

                            } else {


                                e.success({ "Pagination": { TotalRecords: 0 }, "TryoutPlayers": [] });
                            }

                        }
                    },
                    serverPaging: true,
                    serverSorting: true
                },
                pageable: {
                    pageSize: 20,
                    pageSizes: [20, 50, 100],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                sortable: true,
                groupable: false,
                columns: [
                    { field: "", title: "", width: 60 },
                    { field: "FullName", title: "Name", width: 180 },
                    { field: "TryOutNumber", title: "Tryout No.", width: 80 },
                    { field: "Age", title: "Age", width: 50 },
                    { field: "PlayingCategoryName", title: "Play Category", width: 100 },
                    { field: "GraduationYear", title: "Graduation", width: 90 },
                    { field: "PositionName", title: "Position", width: 80, headerTemplate: '<span kendo-tooltip k-content="\'Position\'">Position</span>' },
                    { field: "otherPosition", title: "Other Position", width: 80, headerTemplate: '<span kendo-tooltip k-content="\'Other Position\'">Other Position</span>' },
                    { field: "SeasonTeamName", title: "Team", width: 150 },
                    { field: "Ratings", title: "Rating", width: 60 },
                    { field: "ContractStatus", title: "Contract Status", width: 120 },
                    { field: "HasAttended", title: "Attend", width: 60 },
                    { field: "", title: "Action", width: 180 }
                ],
                rowTemplate: function (dataItem) {

                    var img = dataItem.UserProfileImage;
                    if (img === undefined || img === null || img === "") {
                        img = baseURL + "/Content/assets/images/ppn/user.jpg";
                    }
                    if (dataItem.HasAttended || dataItem.HasAttended === 'true') {
                        dataItem.HasAttended = 'Yes';
                    }
                    else {
                        dataItem.HasAttended = 'No';
                    }

                    var tick = '';
                    if (dataItem.InviteStatus === 'J') {
                        tick = '<i class="fa fa-check notThisClass"></i>';
                    }

                    if (dataItem.Ratings !== null) {
                        dataItem.Ratings = Math.round(dataItem.Ratings * 100) / 100;
                    }

                    //var otherPositionString = "";
                    //var otherPosition = JSON.parse(dataItem.otherPosition);

                    //try {
                    //    if (otherPosition.length) {
                    //        otherPositionString = Array.prototype.map.call(otherPosition, function (item) { return item.PositionName; }).join(",");
                    //    }
                    //} catch (e) {
                    //}


                    var playerLinkHtml = "<td><a href='' ng-click='getPlayerPublicProfile(dataItem.UserId)'>{{dataItem.FullName}}</a>" + tick + "</td>";

                    if (dataItem.InviteStatus === 'P') {
                        playerLinkHtml = "<td><a href='' ng-click='getPlayerPublicProfile(dataItem.UserId)'>{{dataItem.FullName}}</a></td>";
                    }

                    if (!hasProgramTemplate) {
                        playerLinkHtml = "<td><a href='' ng-click='getPlayerPublicProfile(dataItem.UserId)'>{{dataItem.FullName}}</a>" + tick + "</td>";
                    }

                    if (!$scope.isCheckAttendanceTrue) {
                        dataItem.HasAttended = 'No';
                    }

                    var template = "<tr>" +
                        "<td><img class='img-thumbnail' src='" + img + "' alt='' width='40' style='margin-right:5px;'></img></td>" +
                        playerLinkHtml +
                        "<td class='fs-12'>{{dataItem.TryOutNumber}}</td>" +
                        "<td class='fs-12'>{{dataItem.Age}}</td>" +
                        "<td class='fs-12'>{{dataItem.PlayingCategoryName}}</td>" +
                        "<td class='fs-12'>{{dataItem.GraduationYear}}</td>" +
                        "<td class='fs-12'>{{dataItem.PositionName}}</td>" +
                        "<td class='fs-12'>{{dataItem.otherPosition}}</td>" +
                        "<td class='fs-12'>{{dataItem.SeasonTeamName}} <span ng-if='dataItem.LatestPositionName'> ({{dataItem.LatestPositionName}}) </span></td>" +
                        "<td class='fs-12'>{{dataItem.Ratings | number:2}}</td>" +
                        "<td class='fs-12'><span class='" + getLabelTagForStatus(dataItem.ContractStatusName) + "' ng-click=''>{{dataItem.ContractStatusName}}</span></td>" +
                        "<td class='fs-12'>{{dataItem.HasAttended}}</td>" +
                        "<td><span ng-click='_editContractSlider(dataItem.TryOutId)'><i class='fa fa-pencil'> Edit</i></span>" +
                        "<span ng-click='_deleteRegistrar(dataItem.TryOutId, dataItem.FullName)'><i class='fa fa-trash'> Delete</i></span></td>" +
                        "</tr>";

                    return template;
                }
            };


            function removeA(arr) {
                var what, a = arguments, L = a.length, ax;
                while (L > 1 && arr.length) {
                    what = a[--L];
                    while ((ax = arr.indexOf(what)) !== -1) {
                        arr.splice(ax, 1);
                    }
                }
                return arr;
            }

            var getLabelTagForStatus = function (status) {

                if (status === 'Pending') {
                    return 'label label-primary';
                }
                else if (status === 'Offered') {
                    return 'label label-success';
                }
            }

            $scope.isCheckAttendanceTrue = false;
            var checkProgramTemplate = function () {
                if (eventMetaID && eventMetaID !== '0') {
                    API.get('/Scheduler/CheckEventSettings/' + eventMetaID).then(function (data) {
                        if (data.Data) {
                            hasProgramTemplate = data.Data['HasTemplate'];
                            $scope.isCheckAttendanceTrue = data.Data.CheckAttendance;

                        }
                    });
                }
            }

            $scope.reloadPlayerGrid = function () {

                try {
                    $("#registrantTemplateGrid").data("kendoGrid").dataSource.read();

                } catch (ex) {

                    console.log(ex);
                }
            }

            $scope.reloadPlayerGridOnClick = function (showAllInviteesTryout) {
                $scope.showAllInviteesTryout = showAllInviteesTryout;
                $scope.isAllInviteesClicked = true;
                $scope.reloadPlayerGrid();
            };

            $scope._editContractSlider = function (tryoutId) {

                $scope.$parent.openAttendenceContractOfferSlider(tryoutId, $scope.isCheckAttendanceTrue);
            };

            $scope._sendContract = function () {
                return;
            }

            $scope.callFromChildFun = function () {
                try {
                    $("#registrantTemplateGrid").data("kendoGrid").dataSource.read();

                } catch (ex) {

                    console.log(ex);
                }
            };

            $scope.$on('reloadRegistrantGridFromParent', function (event, data) {
                reloadRegistrantGrid();
            });


            var reloadRegistrantGrid = function () {
                $scope.reloadPlayerGrid();
            }

            $scope.showProgramTemplateMessage = function () {
                alert('Program template is not assigned');
            };

            //Execute Program view from tryout registrant view
            $scope.executeEvaluation = function () {
                $rootScope.rs_eventIdForProgramExecute(eventMetaID);
            };

            $scope.executeEvaluationOther = function () {

                if (!hasProgramTemplate) {
                    alert('Program template is not assigned');
                } else {
                    $rootScope.rs_eventIdForProgramExecute(eventMetaID);
                }
            };

            $scope._deleteRegistrar = function (tryoutId, playerName) {
                var deleteMessage = 'You are about to remove player <b>' + playerName + '</b> from the event <b>(' + $scope.tryoutTitle + ')</b>.<br/>To continue click " Yes". Removing coach: <b>'
                    + localStorage._FirstName + ' ' + localStorage._LastName + '</b>.';
                dialogService
                    .showDialog('Delete confirmation', deleteMessage)
                    .then(function () {
                        API.post('/Scheduler/DeleteTryoutPlayer/' + tryoutId).then(function (data) {
                            //$scope.registrantGrid.dataSource.read();
                            try {
                                $("#registrantTemplateGrid").data("kendoGrid").dataSource.read();
                            } catch (e) {
                            }
                        });
                    }, function () {
                        return;
                    });
            }

            $scope.showNotJoinedAlert = function () {
                alert('This user have\'t signed for this event yet.');
            }

            $scope.playerEvalutation = function (tryoutId) {

                var redirect = '/playerevaluation?e=' + eventMetaID + '&t=' + tryoutId;
                $location.url(redirect);
                //<a href='" + baseURL + "/Program/PlayerEvaluation?e=" + eventMetaID + "&t={{dataItem.TryOutId}}'>{{dataItem.FullName}}</a>
            }


            $scope.OpenRegistrantPageSlider = function () {
                $scope.reloadPlayerGrid();
                global.slideModalShow('#RegistrantPageSlider', '.page-header', 'F');

            };

            $scope.RegistrantPageSliderCloseBtn = function () {
                $location.url('/evaluation/');
            };

            $scope.RegistrantPageSliderClose = function () {
                global.slideModalShow('#RegistrantPageSlider', '.page-header', 'F');
                $('#RegistrantPageSlider.popupSlide').removeAttr('size');
            }

            $scope.RegistrantPageSliderCompExp = function () {
                global.slideModalMinMax('#RegistrantPageSlider', '.page-header', 'F');
            };



            //from other module close slider
            $scope.RegistrantPageSliderForOtherModuleCloseBtn = function () {
                global.slideModalShow('#RegistrantPageSlider', '.page-header', 'L');
                $('#RegistrantPageSlider.popupSlide').removeAttr('size');
            }
            $scope.RegistrantPageSliderForOtherModuleCompExp = function () {

                $scope.RegistrantPageSliderCompExp();
            }


        }]);


})(angular.module("AdminCoachModuleSPA"));


