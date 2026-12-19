
(function (module) {


    module.controller('InviteCtrl', ['$scope', 'API', '$window', function ($scope, API, $window) {

        $window.document.title = "Invitations";

        $scope._invite = {
            InviteId: '',
            OrganizationId: '',
            TeamCode: '',
            InviteeEmail: '',
            UserId: '',
            //MemberTypeId: '',
            JoinType: '',
            MemberType: ''
        };

        $scope.SearchText = '';
        var _orgId = 0;
        var datatest = [];
        $scope.JointTypeList = [];

        if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
            _orgId = localStorage._OrgId;
        }
        else {
            location.assign(baseURL + '/admin-c#/redirect');
        }

        $scope.emailValidation = "^[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\\.[a-zA-Z0-9-.]+$";

        var setOrgId = function (isInit) {
            if (_orgId && _orgId !== '0') {
                $scope._invite.OrganizationId = localStorage._OrgId;
                if (isInit) {
                    // GetInviteList();
                }
            }
        }

        var GetJointypeList = function (isInit) {
            API.get('/Invitation/getorginvitationTypelookup').then(function (data) {
                $scope.JointTypeList = [];
                if (data && data["Data"])
                {
                    angular.forEach(data["Data"], function (val) {
                        if (val.Id != "GC") {
                            $scope.JointTypeList.push(val);
                        };
                    });
                }                

                if (isInit) {
                    $scope._invite.JoinType = ($scope.JointTypeList.length > 0) ? $scope.JointTypeList[0].Id : '';
                }
            });
        };

        //var GetTeamCodeList = function (isInit) {
        //    API.get('/Invitation/GetOrgSeasonTeamsSelect/' + $scope._invite.OrganizationId).then(function (data) {
        //        $scope.TeamCodeList = data;
        //        angular.forEach(data, function (item) {
        //            datatest.push(item);
        //        });
        //    });
        //};

        var GetInviteList = function () {
            $scope.filterOptions = {
                OrganizationId: _orgId,
                Page: 1,
                PageSize: 20
                //Dir: dir,
                //Field: field,
            };

            API.getWithParams('/Invitation/getorginvitations', $scope.filterOptions, { ShowLoader: true }).then(function (data) {

                $scope.InviteCoachList = data.Data["OrgInvitations"];
                $('.table').footable();
            });
        };

        setOrgId(true);

        $scope.inviteForm = function () {
            $scope._invite = {};
            setOrgId(false);
            GetJointypeList(true);
            $("#add-inviteCoach").modal('show');
        };

        $scope.filteringEventHandler = function (e) {
            var selected = $('.filter-status').find(':selected').text();
            if (selected && selected.length > 0) {
                e.filter += (e.filter && e.filter.length > 0) ? ' ' + selected : selected;
                e.clear = !e.filter;
            }
        };

        $scope.saveInvite = function () {
            var isValidModel = true;
            if (isValidModel) {
                API.post('/Invitation/orgsendinvitation', JSON.stringify($scope._invite)).then(function (data) {
                    try { $scope.coachInvitationGrid.dataSource.read(); } catch (ex) { }
                    $("#add-inviteCoach").modal('hide');
                });
            };
        }

        $scope.paste = function (event) {
            event.preventDefault();

            var isDuplicateEmail = function (mail) {
                var isDuplicate = false;
                for (var i = 0; i < $scope._invite.InviteeEmail.length; i++) {
                    if ($scope._invite.InviteeEmail[i].text == mail) {
                        isDuplicate = true;
                        break;
                    }
                }
                return isDuplicate;
            };

            var emailString = event.originalEvent.clipboardData.getData('text/plain').trim();
            var emailArray = [];

            if (emailString.indexOf(',') > -1) {
                emailArray = emailString.split(',');
            }
            else if (emailString.indexOf(' ') > -1) {
                emailArray = emailString.split(' ');
            }
            else {
                emailArray = emailString.split('\n');
            }

            for (var i = 0; i < emailArray.length; i++) {
                try {
                    if (!isDuplicateEmail(emailArray[i].trim())) {
                        $scope._invite.InviteeEmail.push({ text: emailArray[i].trim() });
                    }
                } catch (e) {
                    console.log(e);
                }
            };
        }

        $scope.deleteInvite = function (invitationId) {
            if (confirm('Do you want to delete?')) {
                API.post('/Invitation/DelInvitation', "'" + invitationId + "'").then(function (data) {

                    try { $scope.coachInvitationGrid.dataSource.read(); } catch (ex) { }
                });
            }
        }

        $scope.resendInvite = function (obj) {

            if (obj.Status === 'PENDING' || obj.Status === 'ACCEPTED' || obj.Status === 'EXPIRED') {

                $scope._invite = {
                    OrganizationId: _orgId,
                    InviteeEmail: [{ text: obj.Email }],
                    JoinType: ''
                };

                if (obj.JoinType === 'PLAYER') {
                    $scope._invite.JoinType = 'PL';
                }
                else if (obj.JoinType === 'COACH') {
                    $scope._invite.JoinType = 'CO';
                }

                API.post('/Invitation/orgsendinvitation', JSON.stringify($scope._invite)).then(function (data) {
                    $scope._invite = {};
                    setOrgId();
                    try { $scope.coachInvitationGrid.dataSource.read(); } catch (ex) { }
                });
            }
        }


        $scope.coachInvitationGridOptions = {
            dataSource: {
                schema: {
                    data: function (data) {
                        return data["OrgInvitations"] || [];

                    },
                    total: function (data) {
                        return data["Pagination"].TotalRecords || 0;
                    }
                },
                transport: {
                    read: function (e) {

                        var dir = "desc";
                        var field = "Date";
                        if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                            field = e.data.sort[0].field;
                            dir = e.data.sort[0].dir;
                        }

                        $scope.filterOptions = {
                            OrganizationId: _orgId,
                            Page: e.data.page,
                            PageSize: e.data.pageSize,
                            Dir: dir,
                            Field: field,
                            SearchText: $scope.SearchText
                        };

                        API.getWithParams('/Invitation/getorginvitations', $scope.filterOptions, { ShowLoader: false }).then(function (data) {

                            if (data !== undefined && data !== null) {
                                e.success(data["Data"]);
                            }
                            else {
                                e.success({ "Pagination": { TotalRecords: 0 }, "OrgInvitations": [] });
                            }

                        }, function (err) {
                            console.log(err);
                            e.success({ "Pagination": { TotalRecords: 0 }, "OrgInvitations": [] });


                        });
                    }
                },
                pageSize: 20,
                serverPaging: true,
                serverSorting: true
            },
            rowTemplate: kendo.template($("#coachInvitationRowTemplate").html()),
            sortable: true,
            pageable: {
                pageSize: 20,
                pageSizes: [20, 50, 100, 200],
                refresh: true,
                messages: {
                    itemsPerPage: ""
                }
            },

            columns: [
             {
                 title: "Email",
                 field: "Email",
                 width: 200
             }, {
                 title: "Type",
                 field: "JoinType",
                 width: 100
             },
            {
                title: "Status",
                field: "Status",
                width: 100
            },
            {
                title: "Date",
                field: "Date",
                width:150
            },
             {
                 title: "Action",
                 width:240

             }

            ]
        };

        $scope.$watch(
       function ($scope) {
           return $scope.SearchText;
       },
       function (newValue) {
           if (newValue) {

               try { $scope.coachInvitationGrid.dataSource.read(); } catch (ex) { }
           }
           else {

           }
       }
   );


    }]);





})(angular.module('AdminCoachModuleSPA'));
