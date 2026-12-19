(function (module) {
    module.controller('MvTakeSurveyPageCtrl', ['$scope', '$routeParams', '$location', 'API', '$rootScope', '$timeout', 'groupEventDataService', '$filter', 'sharedEventDataService', '$compile',
        function ($scope, $routeParams, $location, API, $rootScope, $timeout, groupEventDataService, $filter, sharedEventDataService, $compile) {


            $scope.userType = window.GlbUserType;
            var _orgId = 0;
            try {
                if (window.GlbOrganizationId && window.GlbOrganizationId !== '0') {
                    _orgId = window.GlbOrganizationId;
                } else {
                    //for browser ..
                    if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                        _orgId = localStorage['_OrgId'];
                    }
                }
            }
            catch (err) {
                console.log(err);
            }

            $scope._eventDetail = {};
            $scope._signUpRequired = {};

            $scope.isCoachAdmin = false;
            $scope.isCoachExecutive = false;
            $scope.isCoach = false;
            $scope.isPlayer = false;

            $scope.dummyOrgLogoURLForReadOnly = baseURL + '/Content/images/dummy-org-img.jpg';

            $scope.availableSeats = '';

            $scope.isEventDetails = false;
            $scope.isEventFound = true;

            $scope.isProgramExecuteEnabled = false;
            $scope.programStatus = false;

            if ($scope.userType == 'coach' || $scope.userType == 'Coach') {
                $scope.isCoach = true;
                if (GlbCoachRole && GlbCoachRole == 'Org_Admin') {
                    $scope.isCoachAdmin = true;
                } else {
                    //for Browser test Case on Coach
                    //var roleList = JSON.parse(localStorage._Roles).ROLELIST;
                    //var currentOrg = angular.copy(global.getMatchedPropertyByProperty(roleList, 'OrganizationId', parseInt(localStorage['_OrgId']), null));
                    //if (currentOrg.RoleName == 'Org_Admin') {
                    //    $scope.isCoachAdmin = true;
                    //}
                }

                if (GlbCoachRole && GlbCoachRole == 'Org_Executive') {
                    $scope.isCoachExecutive = true;
                } else {
                    //for Browser test Case on Coach
                    //var roleList = JSON.parse(localStorage._Roles).ROLELIST;
                    //var currentOrg = angular.copy(global.getMatchedPropertyByProperty(roleList, 'OrganizationId', parseInt(localStorage['_OrgId']), null));
                    //if (currentOrg.RoleName == 'Org_Executive') {
                    //    $scope.isCoachExecutive = true;
                    //}
                }
            }
            if ($scope.userType == 'player' || $scope.userType == 'Player') {
                $scope.isPlayer = true;
            }


            var _currentEventMetaId = 0;
            _currentEventMetaId = $routeParams.eventMetaId;
            $scope._eventData = {};
            $scope._eventData = sharedEventDataService.getData();

            var params = {};
            var vm = this;
            vm.imageType = '';
            vm.imageType = 'F';
            vm.bodyparts = [];
            vm.isCloseBodyPart = 0;

            vm.showOnlyPlayer = (localStorage._UserType == "Player" || localStorage._UserType == "Parent") ? true : false;

            vm.form = {
                model: {},
                submit: function () {

                    var m = vm.form.model;
                    var ansId = 0, ansTxt = '', qtnId = 0, bp = [];
                    var ansModel = [];
                    var length = vm.questions.length;
                    for (var i = 0; i < length; i++) { // qtn loop
                        qtnId = vm.questions[i].QuestionId;
                        //if (m['ans' + qtnId] || m['anstxt' + qtnId]) {
                        //    bp = [];
                        //    angular.forEach(m['bodypartsimg' + qtnId], function (item, $index) {
                        //        bp.push({
                        //            BodypartId: item.BodyPartId,
                        //            BodyPainTypeId: item.BodyPainTypeId,
                        //            Severity: item.Severity
                        //        });
                        //    });
                        //    if (m['anstxt' + qtnId] == 0 || m['anstxt' + qtnId] == '0') {
                        //        m['anstxt' + qtnId] = '';
                        //    }
                        //    ansModel.push({
                        //        QuestionId: qtnId,
                        //        AnsOptionId: m['ans' + qtnId] ? parseInt(m['ans' + qtnId]) : 0,
                        //        AnsText: m['anstxt' + qtnId] ? m['anstxt' + qtnId].toString() : '',
                        //        //BodypartIds: m['bodyparts' + qtnId] ? m['bodyparts' + qtnId] : []
                        //        BodypartIds: bp
                        //    });
                        //}

                        if (vm.questions[i].QuestionTypeLookUpName === 'checkbox') {

                            angular.forEach(vm.questions[i].QuestionOption, function (item, key) {
                                bp = [];
                                angular.forEach(m['bodypartsimg' + qtnId], function (itemb, $index) {
                                    bp.push({
                                        BodypartId: itemb.BodyPartId,
                                        BodyPainTypeId: itemb.BodyPainTypeId,
                                        Severity: itemb.Severity
                                    });
                                });
                                if (item.IsChecked === true) {
                                    ansModel.push({
                                        QuestionId: qtnId,
                                        AnsOptionId: item.QuestionOptionId,
                                        AnsText: m['anstxt' + qtnId] ? m['anstxt' + qtnId].toString() : '',
                                        BodypartIds: bp
                                    });
                                }
                            });
                        } else {
                            if (m['ans' + qtnId] || m['anstxt' + qtnId]) {
                                bp = [];
                                angular.forEach(m['bodypartsimg' + qtnId], function (item, $index) {
                                    bp.push({
                                        BodypartId: item.BodyPartId,
                                        BodyPainTypeId: item.BodyPainTypeId,
                                        Severity: item.Severity
                                    });
                                });
                                ansModel.push({
                                    QuestionId: qtnId,
                                    AnsOptionId: m['ans' + qtnId] ? parseInt(m['ans' + qtnId]) : 0,
                                    AnsText: m['anstxt' + qtnId] ? m['anstxt' + qtnId].toString() : '',
                                    //BodypartIds: m['bodyparts' + qtnId] ? m['bodyparts' + qtnId] : []
                                    BodypartIds: bp
                                });
                            }
                        }
                    }

                    var saveObj = {
                        SurveyUserId: vm.form.dataSource.UserSurveyId,
                        SurveyId: params.SurveyId,
                        EventMetaId: params.EventMetaId,
                        IsSubmitted: true,
                        SurveyAnswers: ansModel
                    };

                    //if (_isParent) {
                    //    saveObj.UserId = _selectedChildUserId;
                    //}
                    // return;

                    API.post('/Survey/SurveyAnswersSubmit', JSON.stringify(saveObj)).then(function (data) {
                        if (params.IsSurveySkipped) {
                            var model = {};
                            model.SkipFlag = false;
                            model.EventMetaId = params.EventMetaId;
                            API.post('/Survey/UserSurveySkipUpdate', model, { ShowLoader: true }).then(function (data) {
                            }, function (res) {
                            });
                        }
                        setTimeout(function () {
                            vm.questions = [];
                            surveyForm = {};
                            $scope.goToEventDetailPage();
                        }, 1000);
                    });
                },
                dataSource: {}
            };
            $scope.isReadOnly = false;
            $scope._surveyName = '';
            $scope._surveyInstruction = '';
            $scope._selectedQtnIdForBodyParts = 0;
            $scope.bodyPainType = [];
            $scope.bodyPainTypeIdVal = '';


            //var formGenerator = function () {
            //    var canWriteOptionList = [], bodyPartOptionList = [];
            //    var tempTextHtml = '', bodyPartHtml = '';
            //    var length = vm.questions.length;

            //    var optionLength = 0, min = '', max = '', elementType = '';
            //    var formHtml = '';
            //    for (var i = 0; i < length; i++) {
            //        tempTextHtml = '';
            //        bodyPartHtml = '';
            //        elementType = vm.questions[i].QuestionTypeLookUpName;

            //        formHtml += '<div class="surveyProInfoWrap">';
            //        formHtml += '<label>' + vm.questions[i].Question + '</label>';

            //        if (elementType === 'number') {

            //            min = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 1, 'OptionText');
            //            max = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 2, 'OptionText');

            //            formHtml += '<div>' + '<p style="display:none;"></p>';

            //            //formHtml += '<select class="form-control" ng-name="page" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '" ng-options="item for item in Range(' + parseInt(min) + ',' + parseInt(max) + ')"></select>';

            //            formHtml += '<div class="range-slider">';
            //            formHtml += '<input class="range-slider__range" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '" type="range" value="' + 0 + '" min="' + min + '" max="' + max + '">';
            //            //formHtml += '<span class="range-slider__value" ng-if="!vm.form.model.anstxt' + vm.questions[i].QuestionId + '">n/a</span>';
            //            formHtml += '<span class="range-slider__value" ng-if="vm.form.model.anstxt' + vm.questions[i].QuestionId + '>0">{{vm.form.model.anstxt' + vm.questions[i].QuestionId + '}}</span>';
            //            formHtml += '</div>';


            //            vm.form.model['anstxt' + vm.questions[i].QuestionId] = parseInt(vm.questions[i].UserSurveyAns.AnsText);

            //            //formHtml += '<input kendo-slider ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '" k-tooltip="{ enabled: true }"  k-large-step="1" style="width: 400px;"';
            //            //// Fill the value
            //            //if (vm.questions[i].UserSurveyAns && vm.questions[i].UserSurveyAns.AnsText) {
            //            //    formHtml += 'value="' + vm.questions[i].UserSurveyAns.AnsText + '"';
            //            //}
            //            //if (vm.questions[i].QuestionOption && vm.questions[i].QuestionOption.length) {
            //            //    min = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 1, 'OptionText');
            //            //    max = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 2, 'OptionText');
            //            //    if (min) {
            //            //        formHtml += ' k-min="' + min + '"';
            //            //    }
            //            //    if (max) {
            //            //        formHtml += ' k-max="' + max + '"';
            //            //    }
            //            //}
            //            //formHtml += '/>';

            //            formHtml += '</div>';
            //        }
            //        //else if (elementType === 'text' || elementType === 'longtext') {
            //        //    formHtml += '<input class="form-control" type="text" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '">';
            //        //}

            //        else if (elementType === 'longtext') {
            //            formHtml += '<textarea rows="3" cols="40" class="form-control"  ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '"></textarea>';
            //        }
            //        else if (elementType === 'text' || elementType === 'shorttext') {
            //            formHtml += '<input class="form-control" type="text" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '">';
            //        }

            //        else if (elementType === 'radio') {

            //            bodyPartOptionList = global.getMatchedListByProperty(vm.questions[i].QuestionOption, 'HasBodyParts', 1);

            //            if (bodyPartOptionList && bodyPartOptionList.length) {
            //                bodyPartHtml = '<div ng-if="';

            //                for (var m = 0; m < bodyPartOptionList.length; m++) {
            //                    if (m > 0) {
            //                        bodyPartHtml += ' || ';
            //                    }
            //                    bodyPartHtml += 'vm.form.model.ans' + vm.questions[i].QuestionId + '==' + bodyPartOptionList[m].QuestionOptionId;
            //                }
            //                bodyPartHtml += '">';
            //                bodyPartHtml += '<span style="display:none;"><select kendo-multi-select="bp' + vm.questions[i].QuestionId + '" k-data-source="vm.bodyparts" k-data-text-field="\'Value\'"' +
            //                    ' k-data-value-field="\'Id\'" k-auto-close="false" k-placeholder="\'Select body parts..\'"';

            //                bodyPartHtml += 'ng-model="vm.form.model.bodyparts' + vm.questions[i].QuestionId + '" style="width: 400px !important;float: left;margin: 10px 0;">';
            //                bodyPartHtml += '</select> </span> <div class="hover-link" ng-click="vm.openBodyPartsSlider(' + vm.questions[i].QuestionId + ')" style="position: relative;left: 15px; display:inline-block;">' +
            //                    '<span>Select</span></div><br><div class="clearfix" ng-show="vm.form.model.bodypartsimg' + vm.questions[i].QuestionId +
            //                    '">' +
            //                    '<div class="table-responsive"><table class="table table-striped table-bordered" ng-if="vm.form.model.bodypartsimg' + vm.questions[i].QuestionId + '.length>0">' +
            //                    '<thead><th>Body Part</th><th>Pain Type</th><th>Severity</th></thead>' +
            //                    '<tbody><tr ng-repeat="b in vm.form.model.bodypartsimg' + vm.questions[i].QuestionId + ' track by $index">' +
            //                    '<td> {{b.DisplayName}}  </td>' +
            //                    '<td> {{b.BodyPainTypeName}}  </td>' +
            //                    '<td> {{b.Severity}}  </td>' +
            //                    '</tr>' +
            //                    '</tbody></table></div>' +
            //                    '' + '' +
            //                    '</div></div>';

            //                bodyPartHtml += '</div>'
            //            }

            //            canWriteOptionList = global.getMatchedListByProperty(vm.questions[i].QuestionOption, 'CanWrite', 1);

            //            if (canWriteOptionList && canWriteOptionList.length) {
            //                tempTextHtml = '<div> <div ng-if="';

            //                for (var k = 0; k < canWriteOptionList.length; k++) {
            //                    if (k > 0) {
            //                        tempTextHtml += ' || ';
            //                    }
            //                    tempTextHtml += 'vm.form.model.ans' + vm.questions[i].QuestionId + '==' + canWriteOptionList[k].QuestionOptionId;
            //                }
            //                tempTextHtml += '">';

            //                tempTextHtml += '<input class="form-control" type="text" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '" placeholder="Please write a note">';
            //                tempTextHtml += "</div></div>";
            //            }

            //            formHtml += '<div class="fs-13" style="margin-left: 10px;">';
            //            optionLength = vm.questions[i].QuestionOption.length;

            //            for (var j = 0; j < optionLength; j++) {
            //                formHtml += '<input id="opt' + vm.questions[i].QuestionOption[j].QuestionOptionId + '" name="opt' + vm.questions[i].QuestionOption[j].QuestionOptionId + '" type="radio" ng-model="vm.form.model.ans' + vm.questions[i].QuestionId +
            //                    '" value="' + vm.questions[i].QuestionOption[j].QuestionOptionId + '" ng-click="getOptVal(' + vm.questions[i].QuestionOption[j].HasBodyParts + ',' + vm.questions[i].QuestionId + ',' + vm.questions[i].QuestionOption[j].QuestionOptionId + ')"><span style="margin: 0 15px 0 5px;font-size:12px;" for="opt' +
            //                    vm.questions[i].QuestionOption[j].QuestionOptionId + '">' + vm.questions[i].QuestionOption[j].OptionText + '</span>';
            //            }
            //            formHtml += '</div>';
            //            formHtml += bodyPartHtml;
            //            formHtml += tempTextHtml;
            //        }
            //        else if (elementType === 'select') {
            //            formHtml += '<select class="form-control" ng-model="vm.form.model.ans' + vm.questions[i].QuestionId + '" ng-options="m.QuestionOptionId as m.OptionText for m in vm.questions[' + i + '].QuestionOption">';
            //            formHtml += '<option value="">Select..</option>';
            //            formHtml += '</select>';
            //        }
            //        else if (elementType === 'multiselect') {
            //            formHtml += '<select kendo-multi-select="multi' + vm.questions[i].QuestionId + '" k-data-source="vm.questions[' + i + '].QuestionOption" ng-model="vm.form.model.ans' +
            //                vm.questions[i].QuestionId + '" k-data-text-field="\'OptionText\'" k-data-value-field="\'QuestionOptionId\'" k-auto-close="false"></select>';
            //            formHtml += '</select>';
            //        }

            //        //formHtml += '<br>';
            //        formHtml += '</div>';
            //    }

            //    $timeout(function () {
            //        initDisplayDropDown();
            //    }, 500);

            //    $("#survey").html("").append(formHtml);
            //    $compile($("#survey").contents())($scope);
            //};


            var formGenerator = function () {
                var canWriteOptionList = [], bodyPartOptionList = [];
                var tempTextHtml = '', bodyPartHtml = '';
                var length = vm.questions.length;

                var optionLength = 0, min = '', max = '', elementType = '';
                var formHtml = '';
                for (var i = 0; i < length; i++) {
                    tempTextHtml = '';
                    bodyPartHtml = '';
                    elementType = vm.questions[i].QuestionTypeLookUpName;

                    formHtml += '<div class="surveyProInfoWrap">';
                    formHtml += '<label>' + vm.questions[i].Question + '</label>';

                    if (elementType === 'number') {

                       //min = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 1, 'OptionText');
                       //max = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 2, 'OptionText');

                        if (vm.questions[i].QuestionOption && vm.questions[i].QuestionOption.length) {
                            min = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 1, 'OptionText');
                            max = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 2, 'OptionText');
                        } else {
                            min = 0;
                            max = 10;
                        }
                        formHtml += '<div>' + '<p style="display:none;"></p>';
                        formHtml += '<div class="range-slider">';
                        formHtml += '<input class="range-slider__range" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '" type="range" value="' + 0 + '" min="' + min + '" max="' + max + '">';
                        formHtml += '<span class="range-slider__value" ng-if="vm.form.model.anstxt' + vm.questions[i].QuestionId + '>0">{{vm.form.model.anstxt' + vm.questions[i].QuestionId + '}}</span>';
                        formHtml += '</div>';
                        vm.form.model['anstxt' + vm.questions[i].QuestionId] = (vm.questions[i].UserSurveyAns.length === 1) ? parseInt(vm.questions[i].UserSurveyAns[0].AnsText) : 0;
                        formHtml += '</div>';
                    }

                    if (elementType === 'decimal') {
                        min = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 1, 'OptionText');
                        max = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 2, 'OptionText');
                        formHtml += '<div>' + '<p style="display:none;"></p>';
                        formHtml += '<div class="range-slider">';
                        formHtml += '<input type="number" class="form-control" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '"style=""';
                        formHtml += 'ng-pattern="/^[0-9]+(\.[0-9]{1,1})?$/"';
                        formHtml += 'min="' + 1 + '"';
                        formHtml += 'max="' + 99.9 + '"';
                        formHtml += 'ng-keyup="vm.getMyDecimal(vm.form.model.anstxt' + vm.questions[i].QuestionId + ',' + vm.questions[i].QuestionId + ')"';
                        formHtml += '/>';
                        formHtml += '</div>';
                        vm.form.model['anstxt' + vm.questions[i].QuestionId] = vm.questions[i].UserSurveyAns.length === 1 ? parseFloat(vm.questions[i].UserSurveyAns[0].AnsText) : 0;
                        formHtml += '</div>';
                    }

                    else if (elementType === 'longtext') {
                        formHtml += '<textarea rows="3" cols="40" class="form-control"  ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '"></textarea>';
                    }
                    else if (elementType === 'text' || elementType === 'shorttext') {
                        formHtml += '<input class="form-control" type="text" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '">';
                    }

                    else if (elementType === 'radio') {

                        bodyPartOptionList = global.getMatchedListByProperty(vm.questions[i].QuestionOption, 'HasBodyParts', 1);

                        if (bodyPartOptionList && bodyPartOptionList.length) {
                            bodyPartHtml = '<div ng-if="';

                            for (var m = 0; m < bodyPartOptionList.length; m++) {
                                if (m > 0) {
                                    bodyPartHtml += ' || ';
                                }
                                bodyPartHtml += 'vm.form.model.ans' + vm.questions[i].QuestionId + '==' + bodyPartOptionList[m].QuestionOptionId;
                            }
                            bodyPartHtml += '">';
                            bodyPartHtml += '<span style="display:none;"><select kendo-multi-select="bp' + vm.questions[i].QuestionId + '" k-data-source="vm.bodyparts" k-data-text-field="\'Value\'"' +
                                ' k-data-value-field="\'Id\'" k-auto-close="false" k-placeholder="\'Select body parts..\'"';

                            bodyPartHtml += 'ng-model="vm.form.model.bodyparts' + vm.questions[i].QuestionId + '" style="width: 400px !important;float: left;margin: 10px 0;">';
                            bodyPartHtml += '</select> </span> <div class="hover-link" ng-click="vm.openBodyPartsSlider(' + vm.questions[i].QuestionId + ')" style="position: relative;left: 15px; display:inline-block;">' +
                                '<span>Select</span></div><br><div class="clearfix" ng-show="vm.form.model.bodypartsimg' + vm.questions[i].QuestionId +
                                '">' +
                                '<div class="table-responsive"><table class="table table-striped table-bordered" ng-if="vm.form.model.bodypartsimg' + vm.questions[i].QuestionId + '.length>0">' +
                                '<thead><th>Body Part</th><th>Pain Type</th><th>Severity</th></thead>' +
                                '<tbody><tr ng-repeat="b in vm.form.model.bodypartsimg' + vm.questions[i].QuestionId + ' track by $index">' +
                                '<td> {{b.DisplayName}}  </td>' +
                                '<td> {{b.BodyPainTypeName}}  </td>' +
                                '<td> {{b.Severity}}  </td>' +
                                '</tr>' +
                                '</tbody></table></div>' +
                                '' + '' +
                                '</div></div>';
                            bodyPartHtml += '</div>';
                        }

                        canWriteOptionList = global.getMatchedListByProperty(vm.questions[i].QuestionOption, 'CanWrite', 1);

                        if (canWriteOptionList && canWriteOptionList.length) {
                            tempTextHtml = '<div> <div ng-if="';

                            for (var k = 0; k < canWriteOptionList.length; k++) {
                                if (k > 0) {
                                    tempTextHtml += ' || ';
                                }
                                tempTextHtml += 'vm.form.model.ans' + vm.questions[i].QuestionId + '==' + canWriteOptionList[k].QuestionOptionId;
                            }
                            tempTextHtml += '">';

                            tempTextHtml += '<input class="form-control" type="text" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '" placeholder="Please write a note">';
                            tempTextHtml += "</div></div>";
                        }

                        formHtml += '<div class="fs-13" style="margin-left: 10px;">';
                        optionLength = vm.questions[i].QuestionOption.length;

                        for (var j = 0; j < optionLength; j++) {
                            formHtml += '<input id="opt' + vm.questions[i].QuestionOption[j].QuestionOptionId + '" name="opt' + vm.questions[i].QuestionOption[j].QuestionOptionId + '" type="radio" ng-model="vm.form.model.ans' + vm.questions[i].QuestionId +
                                '" value="' + vm.questions[i].QuestionOption[j].QuestionOptionId + '" ng-click="getOptVal(' + vm.questions[i].QuestionOption[j].HasBodyParts + ',' + vm.questions[i].QuestionId + ',' + vm.questions[i].QuestionOption[j].QuestionOptionId + ')"><span style="margin: 0 15px 0 5px;font-size:12px;" for="opt' +
                                vm.questions[i].QuestionOption[j].QuestionOptionId + '">' + vm.questions[i].QuestionOption[j].OptionText + '</span>';
                        }
                        formHtml += '</div>';
                        formHtml += bodyPartHtml;
                        formHtml += tempTextHtml;
                    }
                    else if (elementType === 'select') {
                        formHtml += '<select class="form-control" ng-model="vm.form.model.ans' + vm.questions[i].QuestionId + '" ng-options="m.QuestionOptionId as m.OptionText for m in vm.questions[' + i + '].QuestionOption">';
                        formHtml += '<option value="">Select..</option>';
                        formHtml += '</select>';
                    }
                    else if (elementType === 'multiselect') {
                        formHtml += '<select kendo-multi-select="multi' + vm.questions[i].QuestionId + '" k-data-source="vm.questions[' + i + '].QuestionOption" ng-model="vm.form.model.ans' +
                            vm.questions[i].QuestionId + '" k-data-text-field="\'OptionText\'" k-data-value-field="\'QuestionOptionId\'" k-auto-close="false"></select>';
                        formHtml += '</select>';
                    }
                    else if (elementType === 'checkbox') {

                        bodyPartOptionList = global.getMatchedListByProperty(vm.questions[i].QuestionOption, 'HasBodyParts', 1);

                        if (bodyPartOptionList && bodyPartOptionList.length) {
                            bodyPartHtml = '<div ng-if="';

                            for (var m = 0; m < bodyPartOptionList.length; m++) {
                                if (m > 0) {
                                    bodyPartHtml += ' || ';
                                }
                                bodyPartHtml += 'vm.form.model.ans' + vm.questions[i].QuestionId + '==' + bodyPartOptionList[m].QuestionOptionId;
                            }
                            bodyPartHtml += '">';
                            bodyPartHtml += '<span style="display:none;"><select kendo-multi-select="bp' + vm.questions[i].QuestionId + '" k-data-source="vm.bodyparts" k-data-text-field="\'Value\'"' +
                                ' k-data-value-field="\'Id\'" k-auto-close="false" k-placeholder="\'Select body parts..\'"';

                            bodyPartHtml += 'ng-model="vm.form.model.bodyparts' + vm.questions[i].QuestionId + '" style="width: 400px !important;float: left;margin: 10px 0;">';
                            bodyPartHtml += '</select> </span> <span class="hover-link" ng-click="vm.openBodyPartsSlider(' + vm.questions[i].QuestionId + ')" style="position: relative;left: 15px;margin-top:8px;display:inline-block;">' +
                                '<span>Select</span></span><br><div style="margin-left: 15px;" class="clearfix" ng-show="vm.form.model.bodypartsimg' + vm.questions[i].QuestionId +
                                '">' +
                                '<div class="table-responsive"><table class="table table-striped table-bordered" ng-if="vm.form.model.bodypartsimg' + vm.questions[i].QuestionId + '.length>0">' +
                                '<thead><th>Body Part</th><th>Pain Type</th><th>Severity</th></thead>' +
                                '<tbody><tr ng-repeat="b in vm.form.model.bodypartsimg' + vm.questions[i].QuestionId + ' track by $index">' +
                                '<td> {{b.DisplayName}}  </td>' +
                                '<td> {{b.BodyPainTypeName}}  </td>' +
                                '<td> {{b.Severity}}  </td>' +
                                '</tr>' +
                                '</tbody></table></div>' +
                                '' + '' +
                                '</div></div>';
                            bodyPartHtml += '</div>';
                        }

                        canWriteOptionList = global.getMatchedListByProperty(vm.questions[i].QuestionOption, 'CanWrite', 1);

                        if (canWriteOptionList && canWriteOptionList.length) {
                            tempTextHtml = '<div> <div ng-if="';
                            for (var k = 0; k < canWriteOptionList.length; k++) {
                                if (k > 0) {
                                    tempTextHtml += ' || ';
                                }
                                tempTextHtml += 'vm.form.model.ans' + vm.questions[i].QuestionId + '==' + canWriteOptionList[k].QuestionOptionId;
                            }
                            tempTextHtml += '">';
                            tempTextHtml += '<input class="form-control" type="text" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '" placeholder="Please write a note">';
                            tempTextHtml += "</div></div>";
                        }

                        formHtml += '<div class="fs-13" style="margin-left: 10px;">';
                        optionLength = vm.questions[i].QuestionOption.length;

                        //for (var j = 0; j < optionLength; j++) {
                        //    formHtml += '<input type="checkbox" ng-model="vm.form.model.ans' + vm.questions[i].QuestionOption[j].QuestionOptionId + '">' + vm.questions[i].QuestionOption[j].OptionText + '</br>';
                        //}

                        formHtml += '<div class="table-responsive favSportsWrap"><table class="table table-striped table-bordered">' +
                            '<tbody><tr ng-repeat="item in vm.questions[' + i + '].QuestionOption track by $index">' +
                            '<td> <input type="checkbox"  ng-model="item.IsChecked"/>{{item.OptionText}} </td>' +
                            '</tr>' +
                            '</tbody></table></div>';

                        formHtml += '</div>';
                        formHtml += bodyPartHtml;
                        formHtml += tempTextHtml;
                        formHtml += tempTextHtml;
                    }
                    formHtml += '</div>';
                }

                $timeout(function () {
                    initDisplayDropDown();
                }, 500);

                $("#survey").html("").append(formHtml);
                $compile($("#survey").contents())($scope);
            };

            var oldVal = 0;
            vm.getMyDecimal = function (value, qid) {
                if (value === null) {
                    oldVal = value;
                    return;
                }
                if (!value) {
                    vm.form.model['anstxt' + qid] = oldVal;
                    oldVal = vm.form.model['anstxt' + qid];
                    return;
                } else {
                    oldVal = value;
                }
            };

            var _skipSurvey = function (eventMetaId) {
                if (confirm("Are you sure you want to skip survey?")) {
                    var model = {};
                    model.SkipFlag = true;
                    model.EventMetaId = eventMetaId;

                    //if (_isParent) {
                    //	model.UserId = _selectedChildUserId;
                    //}
                    API.post('/Survey/UserSurveySkipUpdate', model, { ShowLoader: false }).then(function (data) {
                        if (callBackFunctionParent) {
                            callBackFunctionParent();
                        }
                        $scope.goToEventDetailPage();
                    }, function (res) {
                        console.log('error');
                        console.log(res);
                    });

                }
            };

            vm._skipSurvey = function () {
                _skipSurvey(_currentEventMetaId);
            };

            var callBackFunctionParent = null;
            var getBodyPartList = function (EventMetaId, SurveyId) {
                API.get('/ActivityBuilder/GetBodyParts', { ShowLoader: true }).then(function (data) {
                    if (data) {
                        vm.bodyparts = data;
                    }
                });
            };
            getBodyPartList($scope._eventData.EventMetaId, $scope._eventData.SurveyId);

            $scope.Range = function (start, end) {
                var result = [];
                for (var i = start; i <= end; i++) {
                    result.push(i);
                }
                return result;
            };

            var initDisplayDropDown = function () {

                $('.trigger-dropdown').on('click', function (e) {
                    e.stopPropagation();
                    //$(this).parents('.ppn-dropdown').find('.p-d-options').css({ 'height': '220px', 'padding': '5px', 'top': '-75px', 'box-shadow': '0 1px 3px rgba(0, 0, 0, 0.12), 0 1px 2px rgba(0, 0, 0, 0.24)', 'border': '1px solid #ccc', 'opacity': 1 });
                    $(this).parents('.ppn-dropdown').find('.p-d-options').css({ 'height': '220px', 'padding': '5px', 'top': '-75px', 'box-shadow': '0 1px 3px rgba(0, 0, 0, 0.12), 0 1px 2px rgba(0, 0, 0, 0.24)', 'border': '1px solid #ccc', 'opacity': 1, 'display': 'block' });

                });
                $('.p-d-options >div').on('click', function (e) {
                    e.stopPropagation();
                    $(this).parents('.ppn-dropdown').find('.p-d-placeholder').html($(this).html());
                });
                $('body').on('click', function () {
                    setTimeout(function () {
                        //$('.p-d-options').css({ 'height': '0px', 'padding': '0px', 'top': '0px', 'box-shadow': 'none', 'border': 'none', 'opacity': 0 });
                        $('.p-d-options').css({ 'height': '0px', 'padding': '0px', 'top': '0px', 'box-shadow': 'none', 'border': 'none', 'opacity': 0, 'display': 'none' });
                    }, 100);
                });

            };

            //var renderSurveyAnswer = function () {
            //    vm.form.model = {};
            //    var m = vm.form.model;
            //    var length = vm.questions.length;
            //    var bodyPartArray = [];

            //    for (var i = 0; i < length; i++) {
            //        if (vm.questions[i].UserSurveyAns) {
            //            vm.form.model['ans' + vm.questions[i].QuestionId] = vm.questions[i].UserSurveyAns.AnsOptionId;
            //            vm.form.model['anstxt' + vm.questions[i].QuestionId] = vm.questions[i].UserSurveyAns.AnsText;
            //            //   vm.form.model['bodyparts' + vm.questions[i].QuestionId] = vm.questions[i].UserSurveyAns.Bodyparts;
            //            bodyPartArray = [];

            //            bodyPartArray = vm.questions[i].UserSurveyAns.Bodyparts;
            //            vm.form.model['bodypartsimg' + vm.questions[i].QuestionId] = [];
            //            if (bodyPartArray && bodyPartArray.length > 0) {

            //                angular.forEach(bodyPartArray, function (item, $index) {

            //                    vm.form.model['bodypartsimg' + vm.questions[i].QuestionId].push({
            //                        //Name: 'Chest',
            //                        //BodyPartId: item.BodypartId,
            //                        //BodyPainTypeName: global.getMatchedPropertyByProperty($scope.bodyPainType, 'Id', item.BodyPainTypeId, 'Value'),
            //                        //BodyPainTypeId: item.BodyPainTypeId,
            //                        //Severity: item.Severity,

            //                        Name: item.BodyPartsLookup,
            //                        BodyPartId: item.BodypartsId,
            //                        DisplayName: global.getMatchedPropertyByProperty(vm.bodyparts, 'LookupName', item.BodyPartsLookup, 'Value'),
            //                        BodyPainTypeName: item.BodyPainTypeLookup,
            //                        BodyPainTypeId: item.BodyPainTypeId,
            //                        Severity: item.Severity
            //                    });

            //                });
            //            }
            //        }
            //    }
            //    //console.log(vm.form.model);
            //    formGenerator();
            //};

            var renderSurveyAnswer = function () {
                vm.form.model = {};
                var m = vm.form.model;
                var length = vm.questions.length;
                var bodyPartArray = [];

                for (var i = 0; i < length; i++) {
                    if (vm.questions[i].UserSurveyAns.length > 0) {

                        if (vm.questions[i].UserSurveyAns.length === 1) {
                            vm.form.model['ans' + vm.questions[i].QuestionId] = vm.questions[i].UserSurveyAns[0].AnsOptionId;
                            vm.form.model['anstxt' + vm.questions[i].QuestionId] = vm.questions[i].UserSurveyAns[0].AnsText;
                        }
                        if (vm.questions[i].QuestionTypeLookUpName === "checkbox") {
                            angular.forEach(vm.questions[i].UserSurveyAns, function (itemA, keyA) {
                                var indx = global.getMatchedIndexByObject(vm.questions[i].QuestionOption, 'QuestionOptionId', itemA.AnsOptionId);
                                if (indx >= 0) {
                                    vm.questions[i].QuestionOption[indx].IsChecked = true;
                                } else {
                                    vm.questions[i].QuestionOption[indx].IsChecked = false;
                                }
                            });

                            //angular.forEach(vm.questions[i].UserSurveyAns, function (item, key) {
                            //    console.log(item.AnsOptionId);
                            //    vm.form.model['ans' + item.AnsOptionId] = true;
                            //    console.log(vm.form.model['ans' + item.AnsOptionId]);
                            //});
                        }

                        bodyPartArray = [];
                        if (vm.questions[i].UserSurveyAns.length === 1) {
                            bodyPartArray = vm.questions[i].UserSurveyAns[0].Bodyparts;
                        }

                        vm.form.model['bodypartsimg' + vm.questions[i].QuestionId] = [];
                        if (bodyPartArray && bodyPartArray.length > 0) {

                            angular.forEach(bodyPartArray, function (item, $index) {

                                vm.form.model['bodypartsimg' + vm.questions[i].QuestionId].push({
                                    Name: item.BodyPartsLookup,
                                    BodyPartId: item.BodypartsId,
                                    DisplayName: global.getMatchedPropertyByProperty(vm.bodyparts, 'LookupName', item.BodyPartsLookup, 'Value'),
                                    BodyPainTypeName: item.BodyPainTypeLookup,
                                    BodyPainTypeId: item.BodyPainTypeId,
                                    Severity: item.Severity
                                });

                            });
                        }
                    }
                }
                //console.log(vm.form.model);
                formGenerator();
            };

            var getSurveyForm = function () {
                var surveyUrl = "";
                surveyUrl = _currentEventMetaId ? ('/Survey/GetUserSurveyQuestionV2/' + $scope._eventData.EventMetaId + '/' + $scope._eventData.SurveyId) : ('/Survey/GetSurveyQuestion/' + $scope._eventData.SurveyId)

                //API.get(surveyUrl).then(function (data) {

                //    if (data && data.Data) {
                //        angular.forEach(data.Data.SurveyQuestionJson.SurveyPages[0].SurveyQuestion, function (item, key) {
                //            if (item.UserSurveyAns.length) {
                //                if (item.QuestionTypeName == "Number") {
                //                    //console.log(item.Question);
                //                    //console.log(item.QuestionTypeName);

                //                    if (item.UserSurveyAns.length === 1) {
                //                        if (!item.UserSurveyAns[0].AnsText || item.UserSurveyAns[0].AnsText == "") {
                //                            item.UserSurveyAns.AnsText = "0";
                //                        }
                //                    }

                //                }
                //            }
                //        });
                //        vm.form.dataSource = data.Data;
                //        //vm.form.model = {};
                //        try {
                //            if (_currentEventMetaId) {
                //                vm.questions = data.Data.SurveyQuestionJson.SurveyPages[0].SurveyQuestion;
                //                $scope._surveyName = data.Data.SurveyQuestionJson.SurveyName;
                //            }
                //            else {
                //                vm.questions = data.Data.SurveyPages[0].SurveyQuestion;
                //                $scope._surveyName = data.Data.SurveyName;
                //            }
                //            renderSurveyAnswer();
                //        } catch (e) {
                //            //console.log(e);
                //        }
                //        //formGenerator();
                //    }
                //});

                API.get(surveyUrl).then(function (data) {
                    if (data && data.Data) {
                        vm.form.dataSource = data.Data;
                        //vm.form.model = {};
                        try {
                            if (_currentEventMetaId) {
                                vm.questions = data.Data.SurveyQuestionJson.SurveyPages[0].SurveyQuestion;
                                $scope._surveyName = data.Data.SurveyQuestionJson.SurveyName;
                                $scope._surveyInstruction = data.Data.SurveyQuestionJson.SurveyInstruction;
                            }
                            else {
                                vm.questions = data.Data.SurveyPages[0].SurveyQuestion;
                                $scope._surveyName = data.Data.SurveyName;
                                $scope._surveyInstruction = data.Data.SurveyQuestionJson.SurveyInstruction;
                            }
                            renderSurveyAnswer();
                        } catch (e) {
                            console.log(e);
                        }
                        //formGenerator();
                    }

                });


            };

            $scope.currentQuesBodyPart = 0;
            $scope.getOptVal = function (bodyPartVal, qId, val) {
                vm.imageType = '';
                vm.imageType = "F";
                $scope.currentQuesBodyPart = val;
                if (bodyPartVal === 1) {
                    vm.openBodyPartsSlider(qId);
                }
            };

            vm.isCloseBodyPart = 0;
            vm.openBodyPartsSlider = function (questionId) {

                $scope._selectedQtnIdForBodyParts = questionId;
                var img = $('.bp_img');
                $('area').mapster('set', false);

                var bp = vm.form.model['bodypartsimg' + questionId];

                if (bp && bp.length) {
                    for (var i = 0; i < bp.length; i++) {
                        var pbtName = bp[i].BodyPainTypeName.toLowerCase();
                        if (pbtName == 'pain') {
                            var redmodel = { "fillColor": "ff3420" };
                            img.mapster('set', true, bp[i].Name, redmodel);
                            // img.mapster('set', true, bp[i].Name, { 'fillColor': '0000ff' });
                        }

                        if (bp[i].BodyPainTypeName == 'soreness' || bp[i].BodyPainTypeName == 'Soreness') {

                            var yellomodel = { "fillColor": "ffff00" };
                            img.mapster('set', true, bp[i].Name, yellomodel);
                        }

                        if (bp[i].BodyPainTypeName == 'tightness' || bp[i].BodyPainTypeName == 'Tightness') {

                            var bluemodel = { "fillColor": "0000ff" };
                            img.mapster('set', true, bp[i].Name, bluemodel);
                        }
                    }
                }

                if (!vm.form.model['bodypartsimg' + $scope._selectedQtnIdForBodyParts]) {
                    vm.form.model['bodypartsimg' + $scope._selectedQtnIdForBodyParts] = [];

                } else {
                    // vm.form.model['bodypartsimg' + $scope._selectedQtnIdForBodyParts] = [];
                }

                if (vm.isCloseBodyPart == 0) {
                    initSlider.callSlider('#bodyPartImage');
                    vm.isCloseBodyPart = 1;
                }

                $('#bodyPartImage .fixed-footer').show();
            };


            vm.bodyPartsSliderCloseBtn = function () {
                vm.isCloseBodyPart = 0;
                $('area').mapster('set', false);
                if (vm.form.model['bodypartsimg' + $scope._selectedQtnIdForBodyParts] < 1) {
                    var QuesData = global.getMatchedListByProperty(vm.questions, 'QuestionId', $scope._selectedQtnIdForBodyParts);
                    var getQuesOptionsIndex = global.getMatchedIndexByObject(QuesData[0].QuestionOption, 'HasBodyParts', 0);
                    var getOptionsObj = QuesData[0].QuestionOption[getQuesOptionsIndex];
                    vm.form.model['ans' + $scope._selectedQtnIdForBodyParts] = getOptionsObj.QuestionOptionId;
                }
                $scope._selectedQtnIdForBodyParts = 0;

                $('#bodyPartImage .fixed-footer').hide();
            };


            vm.getPainType = function (painTypeId) {
                vm._bodyPartQuesAnsModl.bodyPainTypeId = painTypeId;
            };

            vm.getBodyTypePainLookup = function () {

                API.get('/CommonLookup/GetGeneralLookupJSON/BODYPAINTYPE', { ShowLoader: true }).then(function (data) {

                    $scope.bodyPainType = data.BODYPAINTYPE;
                    var htmlBodyType = '<div class="btn-group testHtml" id="surveyBodyPainTypeWrap" ng-model="vm._bodyPartQuesAnsModl.bodyPainTypeId">';

                    angular.forEach($scope.bodyPainType, function (item, $index) {
                        htmlBodyType += '<button class="btn surveyBodyPainTypeItem" ng-click="vm.getPainType(' + item.Id + ')">' + item.Value + '</button>';
                    });
                    htmlBodyType += '</div>';

                    $("#bodyPainTypeId").html("").append(htmlBodyType);
                    $compile($("#bodyPainTypeId").contents())($scope);
                    vm._bodyPartQuesAnsModl.bodyPainTypeId = $scope.bodyPainType[0].Id;

                });
            };

            var init_bodyPartQuesAnsModl = function () {
                vm._bodyPartQuesAnsModl = {
                    bodyPartName: '',
                    bodyPainTypeId: '',
                    bodyPainTypeName: '',
                    severity: 1,
                };


            };

            vm.setBodyPartsPushItem = function (questionId) {

                if (vm._bodyPartQuesAnsModl) {
                    vm.form.model['bodypartsimg' + questionId].push({
                        Name: vm._bodyPartQuesAnsModl.bodyPartName,
                        DisplayName: global.getMatchedPropertyByProperty(vm.bodyparts, 'LookupName', vm._bodyPartQuesAnsModl.bodyPartName, 'Value'),
                        BodyPartId: global.getMatchedPropertyByProperty(vm.bodyparts, 'LookupName', vm._bodyPartQuesAnsModl.bodyPartName, 'Id'),
                        BodyPainTypeName: global.getMatchedPropertyByProperty($scope.bodyPainType, 'Id', vm._bodyPartQuesAnsModl.bodyPainTypeId, 'Value'),
                        BodyPainTypeId: vm._bodyPartQuesAnsModl.bodyPainTypeId,
                        Severity: vm._bodyPartQuesAnsModl.severity
                    });
                };
                vm.openBodyPartsSlider(questionId);

            };

            // on-click OK
            vm.setBodyParts = function (questionId) {
                vm.isCloseBodyPart = 0;
                if (vm.form.model['bodypartsimg' + questionId] < 1) {
                    var QuesData = global.getMatchedListByProperty(vm.questions, 'QuestionId', questionId);
                    var getQuesOptionsIndex = global.getMatchedIndexByObject(QuesData[0].QuestionOption, 'HasBodyParts', 0);
                    var getOptionsObj = QuesData[0].QuestionOption[getQuesOptionsIndex];
                    vm.form.model['ans' + questionId] = getOptionsObj.QuestionOptionId;
                }

                $('#bodyPartImage .fixed-footer').hide();
                //  global.slideModalShow('#bodyPartsSlider', '.page-header', 'S', { "z-index": "10006" });
            };


            vm.getBodyPartPainseverity = function () {

                vm.isCloseBodyPart = 1;
                vm.setBodyPartsPushItem($scope._selectedQtnIdForBodyParts);

                $('#bodyPartImage .fixed-footer').show();
                $('#BodyPartsQuesAnsSlider .fixed-footer').hide();

            };

            vm.bodyPartQuesAnsCloseSlider = function () {

                $('#bodyPartImage .fixed-footer').show();
                $('#BodyPartsQuesAnsSlider .fixed-footer').hide();
            };

            //call from outer scope BodyPartSlider.html
            $scope.OpenbodyPartsQuesAnsSlider = function (e) {

                init_bodyPartQuesAnsModl();
                vm._bodyPartQuesAnsModl.severity = 1;
                $('#severityDisplayId').text(1);

                vm._bodyPartQuesAnsModl.bodyPartName = e.key;
                namebishape = e.key;
                vm._bodyPartQuesAnsModl.DisplayName = global.getMatchedPropertyByProperty(vm.bodyparts, 'LookupName', e.key, 'Value');
                vm.getBodyTypePainLookup();

                initSlider.callSlider('#BodyPartsQuesAnsSlider');

                $('#bodyPartImage .fixed-footer').hide();
                $('#BodyPartsQuesAnsSlider .fixed-footer').show();
            };


            //call from outer scope BodyPartSlider.html
            $scope.removeItemFormPushedArray = function (e) {
                var Index = 0;
                angular.forEach(vm.form.model['bodypartsimg' + $scope._selectedQtnIdForBodyParts], function (item, $index) {
                    if (item.Name == e.key) {
                        Index = $index;
                    }
                });
                vm.form.model['bodypartsimg' + $scope._selectedQtnIdForBodyParts].splice(Index, 1);
            };

            vm.getSideImageValue = function (val) {
                vm.imageType = val;
            };

            $timeout(function () {
                getSurveyForm();
            }, 500);

            $scope.goToEventDetailPage = function () {
                $location.path('/eventdetail/' + $routeParams.eventMetaId);
                //getPbTemplateCoachSummary(tryoutID);
            };

        }]);

})(angular.module('MobileViewModule'));