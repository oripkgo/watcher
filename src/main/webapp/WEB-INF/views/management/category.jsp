<%--
  Created by IntelliJ IDEA.
  User: HAN
  Date: 2024-02-25
  Time: 오후 2:22
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<link rel="stylesheet" type="text/css" href="/resources/css/management-common.css"/>
<link rel="stylesheet" type="text/css" href="/resources/css/management-category.css"/>

<style>
    #category-table tr.dragging {
        opacity: 0.5;
        background-color: #f0f4ff;
    }
    #category-table tr {
        cursor: grab;
    }
    #category-table tr:active {
        cursor: grabbing;
    }
</style>

<form id="managementCategoryForm">
    <div class="layout">
        <!-- 사이드바 -->
        <%@include file="include/menus.jsp" %>

        <!-- 메인 -->
        <main class="main">
            <!-- 등록/수정 -->
            <div class="category-form">
                <h3 id="form-title">카테고리 추가</h3>
                <input type="hidden" id="editing-row">

                <div class="form-group">
                    <label>카테고리 명</label>
                    <input type="text" id="cat-name" name="categoryNm" placeholder="카테고리 이름 입력">
                </div>
                <div class="form-group">
                    <label>주제</label>
                    <select id="cat-topic" name="defalutCategId"
                            class="categorySelect"
                            title="카테고리 주제">
                        <option value="" selected>선택</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>공개 여부</label>
                    <select id="cat-visibility" name="showYn">
                        <option value="Y">공개</option>
                        <option value="N">비공개</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>카테고리 소개</label>
                    <textarea id="cat-desc" name="categoryComents" rows="3"
                              placeholder="카테고리 소개 입력"></textarea>
                </div>
                <div class="form-actions">
                    <button type="button" id="add-btn" onclick="addCategory()">등록</button>
                    <button type="button" id="update-btn" style="display:none;"
                            onclick="updateCategory()">수정</button>
                    <button type="button" id="cancel-btn" style="display:none;"
                            onclick="cancelEdit()">취소</button>
                </div>
            </div>

            <!-- 목록 -->
            <div class="categories">
                <h3>전체 카테고리 목록 <small style="font-weight:normal; font-size:12px;">(행을 드래그하여 순서 변경)</small></h3>
                <table>
                    <thead>
                    <tr>
                        <th style="width:50px;">순서</th>
                        <th>카테고리 명</th>
                        <th>주제</th>
                        <th>공개 여부</th>
                        <th>소개</th>
                        <th>관리</th>
                    </tr>
                    </thead>
                    <tbody id="category-table">
                    </tbody>
                </table>
            </div>
        </main>
    </div>
</form>

<script>
    const categoryInsertUrl = "/management/category";
    const categListSpaceNm = "category_left";
    const categoryMemberListIdNm = "categoryMemberList";
    const categListNm = "category_1st";
    const categSelectNm = "categorySelect";
    const formId = '#managementCategoryForm';

    const CATEGORY_LIST = comm.category.get();
    const MEMBER_CATEGORY_LIST = comm.category.getMember();
    const CATEGORY_MAP = {};
    let draggedRow = null;

    function toggleMenu() {
        document.getElementById('menu').classList.toggle('active');
    }

    function saveCategory(categoryParams, callback) {
        const list = Array.isArray(categoryParams) ? categoryParams : [categoryParams];
        let param = {};
        param.paramJson = JSON.stringify(list);

        comm.request({
            url: categoryInsertUrl,
            method: "POST",
            data: JSON.stringify(param)
        }, function (resp) {
            if (resp.code == '0000') {
                if (callback) {
                    callback(resp['insertIds'] ? JSON.parse(resp['insertIds']) : {});
                }
            }
        });
    }

    function addCategory() {
        const name = document.getElementById('cat-name').value.trim();
        const topic = document.getElementById('cat-topic').value.trim();
        const visibility = document.getElementById('cat-visibility').value;
        const desc = document.getElementById('cat-desc').value.trim();

        if (!name) {
            comm.message.alert("카테고리명을 입력하세요.");
            return;
        }

        const tagId = comm.generateUUID();
        const nextSort = MEMBER_CATEGORY_LIST.length + 1;
        const insertParams = {
            "TAG_ID": tagId,
            "DEFALUT_CATEG_ID": topic,
            "SHOW_YN": visibility,
            "CATEGORY_COMENTS": desc,
            "CATEGORY_NM": name,
            "SORT": nextSort,
            "DELETE_YN": "N"
        };

        saveCategory(insertParams, function (insertIds) {
            insertParams['ID'] = insertIds[insertParams.TAG_ID];
            MEMBER_CATEGORY_LIST.push(insertParams);
            setCategoryMemberList();
            clearForm();
        });
    }

    function editCategory(btn) {
        const categoryId = $(btn).parents("tr").data().ID;
        const target = getCategory(categoryId);

        document.getElementById('form-title').innerText = "카테고리 수정";
        document.getElementById('cat-name').value = target.CATEGORY_NM;
        document.getElementById('cat-topic').value = target.DEFALUT_CATEG_ID;
        document.getElementById('cat-visibility').value = target.SHOW_YN;
        document.getElementById('cat-desc').value = target.CATEGORY_COMENTS;
        document.getElementById('editing-row').value = target.ID;

        document.getElementById('add-btn').style.display = "none";
        document.getElementById('update-btn').style.display = "inline-block";
        document.getElementById('cancel-btn').style.display = "inline-block";
    }

    function updateCategory() {
        const rowId = document.getElementById('editing-row').value;
        const row = getCategory(rowId);

        row.CATEGORY_NM = document.getElementById('cat-name').value;
        row.DEFALUT_CATEG_ID = document.getElementById('cat-topic').value;
        row.SHOW_YN = document.getElementById('cat-visibility').value;
        row.CATEGORY_COMENTS = document.getElementById('cat-desc').value;

        saveCategory(row, function () {
            setCategoryMemberList();
            cancelEdit();
        });
    }

    function getCategory(categoryId) {
        return MEMBER_CATEGORY_LIST.find(item => String(item.ID) === String(categoryId));
    }

    function deleteCategory(btn) {
        comm.message.confirm("정말 삭제하시겠습니까?", function (isOk) {
            if (isOk) {
                const categoryId = $(btn).parents("tr").data().ID;
                const target = getCategory(categoryId);

                if (target) {
                    target.DELETE_YN = "Y";
                }

                saveCategory(target, function () {
                    const index = MEMBER_CATEGORY_LIST.findIndex(item => String(item.ID) === String(categoryId));
                    if (index !== -1) {
                        MEMBER_CATEGORY_LIST.splice(index, 1);
                    }

                    setCategoryMemberList();
                });
            }
        });
    }

    function cancelEdit() {
        clearForm();
        document.getElementById('form-title').innerText = "카테고리 추가";
        document.getElementById('add-btn').style.display = "inline-block";
        document.getElementById('update-btn').style.display = "none";
        document.getElementById('cancel-btn').style.display = "none";
    }

    function clearForm() {
        document.getElementById('cat-name').value = "";
        document.getElementById('cat-topic').value = "";
        document.getElementById('cat-visibility').value = "Y";
        document.getElementById('cat-desc').value = "";
        document.getElementById('editing-row').value = "";
    }

    function setCategorySelectElement() {
        CATEGORY_LIST.forEach(function (obj) {
            const option = $("<option></option>");

            $(option).text(obj.CATEGORY_NM);
            $(option).attr("value", obj.ID);

            $(option).data(obj);
            $("." + categSelectNm).append(option);

            CATEGORY_MAP[obj.ID] = obj.CATEGORY_NM;
        });
    }

    function syncSortOrderAndSave() {
        const rows = Array.from(document.querySelectorAll('#category-table tr'));
        const reorderedList = [];

        rows.forEach(function (tr, idx) {
            const categoryId = $(tr).data('ID');
            const target = getCategory(categoryId);
            if (target) {
                const nextSort = idx + 1;
                target.SORT = nextSort;
                $(tr).data('SORT', nextSort);
                $(tr).find('.sort-num').text(nextSort);

                reorderedList.push({
                    ...target,
                    SORT: nextSort,
                    DELETE_YN: target.DELETE_YN || 'N'
                });
            }
        });

        MEMBER_CATEGORY_LIST.sort(function (a, b) {
            return (a.SORT || 999) - (b.SORT || 999);
        });

        if (reorderedList.length > 0) {
            saveCategory(reorderedList);
        }
    }

    function bindRowDragEvents(trEl) {
        trEl.setAttribute('draggable', 'true');

        trEl.addEventListener('dragstart', function (e) {
            draggedRow = trEl;
            trEl.classList.add('dragging');
            e.dataTransfer.effectAllowed = 'move';
        });

        trEl.addEventListener('dragover', function (e) {
            e.preventDefault();
            e.dataTransfer.dropEffect = 'move';

            if (!draggedRow || draggedRow === trEl) return;

            const tbody = trEl.parentNode;
            const rect = trEl.getBoundingClientRect();
            const after = (e.clientY - rect.top) > (rect.height / 2);

            if (after) {
                tbody.insertBefore(draggedRow, trEl.nextSibling);
            } else {
                tbody.insertBefore(draggedRow, trEl);
            }
        });

        trEl.addEventListener('dragend', function () {
            if (draggedRow) {
                draggedRow.classList.remove('dragging');
            }
            draggedRow = null;
            syncSortOrderAndSave();
        });
    }

    function setCategoryMemberList() {
        $("#category-table").empty();
        MEMBER_CATEGORY_LIST.forEach(function (obj, idx) {
            const sortVal = obj.SORT != null ? obj.SORT : (idx + 1);
            obj.SORT = sortVal;

            const tr = $("<tr id='row-" + obj.ID + "'></tr>");
            const categoryName = obj.CATEGORY_NM;
            const categoryShowYn = obj.SHOW_YN === 'Y' ? '공개' : '비공개';
            const categoryType = CATEGORY_MAP[obj.DEFALUT_CATEG_ID] || '';
            const categoryDesc = obj.CATEGORY_COMENTS || '';

            $(tr).append(`
            <td class="sort-num">\${sortVal}</td>
            <td>\${categoryName}</td>
            <td>\${categoryType}</td>
            <td>\${categoryShowYn}</td>
            <td class="desc">\${categoryDesc}</td>
            <td class="actions">
                <button type="button" onclick="editCategory(this)">수정</button>
                <button type="button" onclick="deleteCategory(this)">삭제</button>
            </td>
        `);

            $(tr).data(obj);
            $("#category-table").append(tr);
            bindRowDragEvents(tr[0]);
        });
    }

    function initCategory() {
        setCategorySelectElement();
        setCategoryMemberList();
    }

    initCategory();
</script>