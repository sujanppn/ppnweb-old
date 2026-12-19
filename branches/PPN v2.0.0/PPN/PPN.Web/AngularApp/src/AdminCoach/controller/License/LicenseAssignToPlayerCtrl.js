
(function (module) {

    module.controller('LicenseAssignToPlayerCtrl', ['$scope', 'API', '$timeout', 'dialogService', function ($scope, API, $timeout, dialogService) {
        var _orgId = 0;
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = parseInt(localStorage._OrgId);
        }
        $scope.defaultUserImage = baseURL + "/Content/assets/images/ppn/user.jpg";
        $scope.viewModel = {};

        //$scope.MoveToSeasonSliderCompExp = function () {
        //    global.slideModalMinMax('#MoveToSeasonSlider', '.page-header', 'S');
        //};
        $scope._search = {};
        $scope.addLicenseToPlayer = function () {
            $scope._search = {};
            isFirstLoad = false;
            $scope.playerListPush = [];
            var PlayerListGrid = $("#PlayerListGrid").data("kendoGrid");
            PlayerListGrid.dataSource.page(1);
            global.slideModalShow('#playerListForAssignLicenseSlider', '.page-header', 'M');
        };

        $scope.playerListForAssignLicenseSliderCloseBtn = function () {
            global.slideModalShow('#playerListForAssignLicenseSlider', '.page-header', 'M');
            $('#playerListForAssignLicenseSlider.popupSlide').attr('size', '');
        };

        $scope.playerList = [];
        $scope.playerListPush = [];

        var isFirstLoad = true;
        $timeout(function () {
            $scope.playerList_kOptions = {
                dataSource: {
                    schema: {
                        data: function (data) {
                            if (data && data["Players"]) {
                                return data["Players"] || [];
                            } else {
                                return [];
                            }
                        },
                        total: function (data) {
                            if (data && data["Pagination"]) {
                                return data["Pagination"].TotalRecords || 0;
                            } else {
                                return 0;
                            }
                        }
                    },
                    transport: {
                        read: function (e) {
                            var dir = "asc";
                            var field = "PlayerName";
                            if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                field = e.data.sort[0].field;
                                dir = e.data.sort[0].dir;
                            }
                            var filterOptions = {
                                OrgId: _orgId,
                                PageNumber: e.data.page,
                                PageSize: e.data.pageSize,
                                Dir: dir,
                                Field: field,
                                PlayerName: $scope._search.PlayerName,
                                NonSeasonPlayerOnly: "",
                                IsOrgMemberOnly: "",
                                UserStatuses: 'releasedUserstatus,activeUserstatus,inactiveUserstatus'
                            };

                            if (isFirstLoad) {
                                e.success({ "Pagination": { TotalRecords: 0 }, "Players": [] });
                                return;
                            }

                            API.getWithParams('/orgplayer/Get', filterOptions, {ShowLoader:true}).then(function (data) {
                                if (data !== undefined && data !== null) {
                                    angular.forEach(data.Data.Players, function (item, key) {
                                        if (item.UserProfileImage != null && item.UserProfileImage != '' && typeof item.UserProfileImage != 'undefined') {
                                            item.UserProfileImage = item.UserProfileImage + '?d=' + (new Date()).getMilliseconds();
                                        }
                                    });

                                    var checkListCount = 0;
                                    var dataList = data["Data"].Players;
                                    angular.forEach($scope.playerListPush, function (obj, key) {
                                        angular.forEach(dataList, function (dObj, key) {
                                            if (obj.UserId === dObj.UserId) {
                                                dObj.IsChecked = true;
                                                $('#chk_p' + obj.UserId).prop('checked', true);
                                                checkListCount = checkListCount + 1;
                                            }
                                        });
                                    });
                                    if (dataList.length === checkListCount) {
                                        $('#chk_pAll').prop('checked', true);
                                    }
                                    else {
                                        $('#chk_pAll').prop('checked', false);
                                    }
                                    $scope.playerList = dataList;

                                    e.success(data["Data"]);
                                }
                                else {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "Players": [] });
                                }
                            }, function (err) {
                                e.success({ "Pagination": { TotalRecords: 0 }, "Players": [] });
                            });
                        }
                    },
                    pageSize: 100,
                    serverPaging: true,
                    serverSorting: true
                },
                rowTemplate: kendo.template($("#playerListTemplate").html()),
                sortable: true,
                pageable: {
                    pageSize: 100,
                    pageSizes: [50, 100, 500, 1000, 2000],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                columns: [
                 {
                     headerTemplate: "<input type='checkbox' class='k-checkbox' id='chk_pAll' ng-click='selectAllPlayers()' /><label class='k-checkbox-label' for='chk_pAll'></label>",
                     width: 30
                 }, {
                     title: "",
                     field: "",
                     width: 50
                 },
                {
                    title: "Player Name",
                    field: "PlayerName",
                    width: 200
                }, {
                    title: "Gender",
                    field: "Gender",
                    width: 55
                },
                {
                    title: "Birth Date",
                    field: "BirthDate",
                    width: 120
                },
                 {
                     title: "Rank",
                     field: "PlayerRank",
                     width: 45
                 },
                {
                    title: "Graduation",
                    field: "GraduationYear",
                    width: 80
                },
                ]
            };
        }, 2000);

        $scope.playerSearch = function () {
            var PlayerListGrid = $("#PlayerListGrid").data("kendoGrid");
            PlayerListGrid.dataSource.page(1);
        };

        $timeout(function () {
            $scope.playerLicenseList_kOptions = {
                dataSource: {
                    schema: {
                        data: function (data) {
                            if (data) {
                                return data["PlayerWithLicenseListModel"] || [];
                            } else {
                                return [];
                            }
                        },
                        total: function (data) {
                            if (data && data["Pagination"]) {
                                return data["Pagination"].TotalRecords || 0;
                            } else {
                                return 0;
                            }
                        }
                    },
                    transport: {
                        read: function (e) {
                            var dir = "asc";
                            var field = "PlayerName";
                            if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                field = e.data.sort[0].field;
                                dir = e.data.sort[0].dir;
                            }
                            var PlyerHaveLicenseGetViewModel = {
                                OrganizationId: _orgId,
                                PageNumber: e.data.page,
                                PageSize: e.data.pageSize,
                               // Dir: dir,
                               // Field: field,
                                ShowAll: false,
                            };
                            API.getWithParams('/License/GetPlayerListHavingLicense', PlyerHaveLicenseGetViewModel).then(function (data) {
                                if (data !== undefined && data !== null) {
                                    e.success(data["Data"]);
                                }
                                else {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "PlayerWithLicenseListModel": [] });
                                }
                            }, function (err) {
                                e.success({ "Pagination": { TotalRecords: 0 }, "PlayerWithLicenseListModel": [] });
                            });
                        }
                    },
                    pageSize: 20,
                    serverPaging: true,
                    serverSorting: true
                },
                rowTemplate: kendo.template($("#playerLicenseListTemplate").html()),
                sortable: true,
                pageable: {
                    pageSize: 20,
                    pageSizes: [20,50, 100, 500, 1000, 2000],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                columns: [
                {
                    title: "Player Name",
                    field: "PlayerName",
                    width: 200
                },
                {
                    title: "Birth Date",
                    field: "DOB",
                    width: 120
                },
                {
                    title: "Graduation",
                    field: "GraduationYear",
                    width: 80
                },
                {
                    title: "License Type",
                    field: "LicenseType",
                    width: 80
                },
                ]
            };
        });


        $scope.selectAllPlayers = function () {
            var len = $scope.playerList.length;

            if ($('#chk_pAll').prop('checked') == true) {
                for (var i = 0; i < len; i++) {
                    if (!global.getMatchedCountByProperty($scope.playerListPush, 'UserId', $scope.playerList[i].UserId)) {
                        $scope.playerListPush.push({ UserId: $scope.playerList[i].UserId, PlayerName: $scope.playerList[i].PlayerName });
                        $('#chk_p' + $scope.playerList[i].UserId).prop('checked', true);
                    }
                }
            }
            else {
                for (var i = 0; i < len; i++) {

                    angular.forEach($scope.playerListPush, function (obj, key) {
                        angular.forEach($scope.playerList, function (dObj, key) {
                            if (obj.UserId === dObj.UserId) {
                                var index = global.getMatchedIndexByObject($scope.playerListPush, 'UserId', obj.UserId)
                                if (index >= 0) {
                                    $scope.playerListPush.splice(index, 1);
                                }
                            }
                        });
                    });

                    $('#chk_p' + $scope.playerList[i].UserId).prop('checked', false);
                    $('#chk_p' + $scope.playerList[i].UserId).removeAttr('checked');
                    //$scope.invitessListPush = [];
                }
            }
        };


        $scope.checkboxChecked = function (item, isTrue) {
            var checkBoxid = item.UserId;
            if (isTrue) {
                $scope.playerListPush.push({ UserId: item.UserId, PlayerName: item.PlayerName });
            }
            else {
                var index = global.getMatchedIndexByObject($scope.playerListPush, 'UserId', item.UserId)
                if (index >= 0) {
                    $scope.playerListPush.splice(index, 1);
                }
            }
        };

        $scope.AssignLicenseToPlayer = function () {
            var tempList = [];
            angular.forEach($scope.playerListPush, function (item, Key) {
                tempList.push(item.UserId);
            });
            dialogService.showDialog("Confirmation", "Are your sure want to assing license?").then(function (res) {
                var model = {};
                model.OrganizationId = _orgId;
                model.UserIdCsv = tempList.toString();
                API.post('/License/AssignLicenseToPlayer', model).then(function () {
                    $scope.playerListPush = [];
                    $scope.playerListForAssignLicenseSliderCloseBtn();
                });
            });
        };

    }])

})(angular.module('AdminCoachModuleSPA'));